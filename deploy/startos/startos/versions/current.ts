import { VersionInfo, IMPOSSIBLE } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '1.2.1:0',
  releaseNotes: {
    en_US: 'Security, reliability and privacy fixes for Hodler 1.2.1.',
    es_ES: 'Correcciones de seguridad, fiabilidad y privacidad para Hodler 1.2.1.',
    de_DE: 'Sicherheits-, Zuverlässigkeits- und Datenschutzfehlerbehebungen für Hodler 1.2.1.',
    pl_PL: 'Poprawki bezpieczeństwa, niezawodności i prywatności dla Hodler 1.2.1.',
    fr_FR: 'Corrections de sécurité, de fiabilité et de confidentialité pour Hodler 1.2.1.',
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
