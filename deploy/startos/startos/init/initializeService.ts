import { utils } from '@start9labs/start-sdk'
import { sdk } from '../sdk'
import { storeJson } from '../fileModels/store.json'

const secret = (len: number) =>
  utils.getDefaultString({ charset: 'a-z,A-Z,0-9', len })

export const initializeService = sdk.setupOnInit(async (effects) => {
  // Generate every secret that is missing, on install and on every later init,
  // but never replace an existing one: the keys protect sessions and stored
  // exchange credentials.
  const current = await storeJson.read().once()

  await storeJson.merge(effects, {
    postgresPassword: current?.postgresPassword ?? secret(32),
    jwtSecretKey: current?.jwtSecretKey ?? secret(64),
    apiKeyEncryptionKey: current?.apiKeyEncryptionKey ?? secret(64),
  })
})
