import { FileHelper, z } from '@start9labs/start-sdk'
import { sdk } from '../sdk'
import { defaultEsploraUrl } from '../utils'

const shape = z.looseObject({
  // The database credential for main.ts and for pg_dump in backups.ts.
  postgresPassword: z.string().optional().catch(undefined),
  // Hodler's session signing key. Regenerating it signs every device out.
  jwtSecretKey: z.string().optional().catch(undefined),
  // Encrypts stored exchange API credentials. Regenerating it makes them unreadable.
  apiKeyEncryptionKey: z.string().optional().catch(undefined),
  // Esplora-compatible REST API used to read watch-only wallet history.
  esploraUrl: z.string().catch(defaultEsploraUrl),
  // Optional third-party news headlines and fear and greed index.
  marketFeedsEnabled: z.boolean().catch(true),
})

export const storeJson = FileHelper.json(
  { base: sdk.volumes.startos, subpath: 'store.json' },
  shape,
)
