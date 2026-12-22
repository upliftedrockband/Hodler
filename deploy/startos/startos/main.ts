import { storeJson } from './fileModels/store.json'
import { i18n } from './i18n'
import { sdk } from './sdk'
import { postgresDb, postgresPort, postgresUser, uiPort } from './utils'

export const main = sdk.setupMain(async ({ effects }) => {
  console.info(i18n('Starting Hodler!'))

  const store = await storeJson.read().const(effects)
  if (
    !store?.postgresPassword ||
    !store.jwtSecretKey ||
    !store.apiKeyEncryptionKey
  ) {
    throw new Error('Hodler secrets are missing from store.json')
  }

  const postgresSub = sdk.SubContainer.of(
    effects,
    { imageId: 'postgres' },
    sdk.Mounts.of().mountVolume({
      volume: sdk.volumes.db,
      subpath: null,
      mountpoint: '/var/lib/postgresql',
      readonly: false,
    }),
    'postgres-sub',
  )

  const appSub = sdk.SubContainer.of(
    effects,
    { imageId: 'main' },
    sdk.Mounts.of(),
    'hodler-sub',
  )

  return sdk.Daemons.of(effects)
    .addDaemon('postgres', {
      subcontainer: postgresSub,
      exec: {
        command: sdk.useEntrypoint(['-c', 'listen_addresses=127.0.0.1']),
        env: {
          POSTGRES_USER: postgresUser,
          POSTGRES_PASSWORD: store.postgresPassword,
          POSTGRES_DB: postgresDb,
          PGDATA: '/var/lib/postgresql/data',
        },
      },
      ready: {
        display: i18n('Database'),
        fn: async (signal) => {
          const { exitCode } = await postgresSub.exec(
            [
              'pg_isready',
              '-U',
              postgresUser,
              '-d',
              postgresDb,
              '-h',
              '127.0.0.1',
            ],
            { abort: signal },
          )
          return exitCode === 0
            ? { result: 'success', message: i18n('PostgreSQL is ready') }
            : {
                result: 'starting',
                message: i18n('Waiting for PostgreSQL to be ready'),
              }
        },
      },
      requires: [],
    })
    .addDaemon('hodler', {
      subcontainer: appSub,
      exec: {
        command: sdk.useEntrypoint(),
        env: {
          POSTGRES_HOST: '127.0.0.1',
          POSTGRES_PORT: String(postgresPort),
          POSTGRES_USER: postgresUser,
          POSTGRES_PASSWORD: store.postgresPassword,
          POSTGRES_DB: postgresDb,
          JWT_SECRET_KEY: store.jwtSecretKey,
          API_KEY_ENCRYPTION_KEY: store.apiKeyEncryptionKey,
          // The first account becomes the owner; sign-up closes afterwards.
          REGISTRATION_MODE: 'FirstUserOnly',
          BITCOIN_ESPLORA_URL: store.esploraUrl,
          Bitcoin__AutoDetectLocalEsplora: 'false',
          ASPNETCORE_HTTP_PORTS: String(uiPort),
          // Unset, Hodler believes X-Forwarded-For from any service on the server.
          ForwardedHeaders__KnownProxies__0: await sdk.getOsIp(effects),
        },
      },
      ready: {
        display: i18n('Web Interface'),
        gracePeriod: 120_000,
        // Registration status allows 30 requests per minute per address.
        trigger: sdk.trigger.statusTrigger(30_000, {
          starting: 5_000,
          failure: 5_000,
        }),
        // Registration status reads the accounts table, so it only succeeds after
        // the startup migrations have created the schema.
        fn: (signal) =>
          sdk.healthCheck.checkWebUrl(
            effects,
            `http://127.0.0.1:${uiPort}/api/auth/registration`,
            {
              accept: (r) => r.ok,
              signal,
              successMessage: i18n('Hodler is ready'),
              errorMessage: i18n('Hodler is not ready'),
            },
          ),
      },
      requires: ['postgres'],
    })
})
