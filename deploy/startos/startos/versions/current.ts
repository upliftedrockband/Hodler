import { VersionInfo, IMPOSSIBLE } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '1.2.0:0',
  releaseNotes: {
    en_US: 'Initial release of Hodler for StartOS.',
    es_ES: 'Primera versión de Hodler para StartOS.',
    de_DE: 'Erste Version von Hodler für StartOS.',
    pl_PL: 'Pierwsze wydanie Hodler dla StartOS.',
    fr_FR: 'Première version de Hodler pour StartOS.',
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
