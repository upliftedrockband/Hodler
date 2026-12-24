import { VersionInfo, IMPOSSIBLE } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '1.2.2:0',
  releaseNotes: {
    en_US:
      'More reliable wallet sync: clearer sync status, retries are rate-limited and never queue twice, and the portfolio chart refreshes when a wallet that counts as an investment finishes syncing. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.2',
    es_ES:
      'Sincronización de carteras más fiable: estado de sincronización más claro, los reintentos tienen límite de frecuencia y nunca se duplican, y el gráfico de la cartera se actualiza cuando termina de sincronizarse una cartera que cuenta como inversión. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.2',
    de_DE:
      'Zuverlässigere Wallet-Synchronisierung: klarerer Synchronisierungsstatus, Wiederholungsversuche sind ratenbegrenzt und werden nie doppelt eingereiht, und das Portfolio-Diagramm wird aktualisiert, wenn eine als Investition zählende Wallet die Synchronisierung abschließt. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.2',
    pl_PL:
      'Niezawodniejsza synchronizacja portfeli: czytelniejszy status synchronizacji, ponowienia mają limit częstotliwości i nigdy nie trafiają do kolejki dwukrotnie, a wykres portfela odświeża się po zakończeniu synchronizacji portfela liczonego jako inwestycja. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.2',
    fr_FR:
      "Synchronisation des portefeuilles plus fiable : statut de synchronisation plus clair, les nouvelles tentatives sont limitées en fréquence et ne sont jamais mises en file d'attente deux fois, et le graphique du portefeuille est actualisé lorsqu'un portefeuille compté comme investissement termine sa synchronisation. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.2",
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
