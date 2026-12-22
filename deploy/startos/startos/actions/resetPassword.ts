import { T, utils } from '@start9labs/start-sdk'
import { pbkdf2Sync, randomBytes, randomUUID } from 'crypto'
import { storeJson } from '../fileModels/store.json'
import { i18n } from '../i18n'
import { sdk } from '../sdk'
import { postgresDb, postgresUser } from '../utils'

const { InputSpec, Value } = sdk

const runSql = async (
  effects: T.Effects,
  sql: string,
  variables: Record<string, string> = {},
) => {
  const password = await storeJson.read((s) => s.postgresPassword).once()
  if (!password) throw new Error('No postgres password found in store.json')

  return sdk.SubContainer.withTemp(
    effects,
    { imageId: 'postgres' },
    null,
    'reset-password',
    async (sub) => {
      const { stdout } = await sub.execFail(
        [
          'psql',
          '-qAt',
          '-v',
          'ON_ERROR_STOP=1',
          ...Object.entries(variables).flatMap(([k, v]) => ['-v', `${k}=${v}`]),
          '-h',
          '127.0.0.1',
          '-U',
          postgresUser,
          '-d',
          postgresDb,
        ],
        { env: { PGPASSWORD: password }, input: sql },
      )
      return String(stdout).trim()
    },
  )
}

const adminAccounts = `WITH admins AS (
  SELECT u."Id", u."Email", u."CreatedAt"
  FROM "AspNetUsers" u
  JOIN "AspNetUserRoles" ur ON ur."UserId" = u."Id"
  JOIN "AspNetRoles" r ON r."Id" = ur."RoleId"
  WHERE r."NormalizedName" = 'ADMIN'
)`

const getAdmins = async (effects: T.Effects): Promise<Record<string, string>> =>
  JSON.parse(
    await runSql(
      effects,
      `${adminAccounts}
       SELECT coalesce(json_object_agg("Id", "Email" ORDER BY "CreatedAt"), '{}')
       FROM admins;`,
    ),
  )

// ASP.NET Core Identity's V3 format: marker, PRF (2 = HMAC-SHA512), iterations, salt length, salt, key
const hashPassword = (password: string) => {
  const iterations = 100_000
  const salt = randomBytes(16)
  const header = Buffer.alloc(13)
  header.writeUInt8(1, 0)
  header.writeUInt32BE(2, 1)
  header.writeUInt32BE(iterations, 5)
  header.writeUInt32BE(salt.length, 9)
  return Buffer.concat([
    header,
    salt,
    pbkdf2Sync(password, salt, iterations, 32, 'sha512'),
  ]).toString('base64')
}

export const resetPassword = sdk.Action.withInput(
  'reset-password',
  async () => ({
    name: i18n('Reset Administrator Password'),
    description: i18n(
      'Give an administrator a new random password, for when it is forgotten',
    ),
    warning: i18n(
      'Replaces the current password and signs the account out within 15 minutes. Two-factor authentication stays on.',
    ),
    allowedStatuses: 'only-running',
    group: null,
    visibility: 'enabled',
  }),
  InputSpec.of({
    account: Value.dynamicSelect(async ({ effects }) => {
      const values = await getAdmins(effects)
      return {
        name: i18n('Account'),
        default: Object.keys(values)[0] ?? null,
        values,
      }
    }),
  }),
  async () => {},
  async ({ effects, input }) => {
    const password = utils.getDefaultString({
      charset: 'a-z,A-Z,0-9',
      len: 24,
    })

    // An open action form may outlive an account's administrator role.
    const email = await runSql(
      effects,
      `${adminAccounts}
       UPDATE "AspNetUsers"
       SET "PasswordHash" = :'hash',
           "SecurityStamp" = :'stamp',
           "ConcurrencyStamp" = :'stamp',
           "RefreshTokenHash" = NULL,
           "RefreshTokenExpiry" = NULL
       WHERE "Id" = :'id' AND "Id" IN (SELECT "Id" FROM admins)
       RETURNING "Email";`,
      { hash: hashPassword(password), stamp: randomUUID(), id: input.account },
    )
    if (!email) throw new Error(i18n('That account is not an administrator'))

    return {
      version: '1',
      title: i18n('Password Reset'),
      message: i18n(
        'Sign in with this password, then choose your own in Hodler. If Hodler rejects it after several failed attempts, restart the service or wait 15 minutes.',
      ),
      result: {
        type: 'group',
        value: [
          {
            type: 'single',
            name: i18n('Email'),
            description: null,
            value: email,
            masked: false,
            copyable: true,
            qr: false,
            launchable: false,
          },
          {
            type: 'single',
            name: i18n('Password'),
            description: null,
            value: password,
            masked: true,
            copyable: true,
            qr: false,
            launchable: false,
          },
        ],
      },
    }
  },
)
