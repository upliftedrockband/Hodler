import { VersionInfo, IMPOSSIBLE } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '1.2.6:0',
  releaseNotes: {
    en_US:
      'Sessions no longer end after 15 minutes, restoring a backup brings back removed transactions, transaction times keep their time zone, decimal commas are accepted, and transactions can be exported as CSV from the transactions page. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.6',
    es_ES:
      'Las sesiones ya no terminan a los 15 minutos, restaurar una copia recupera las transacciones eliminadas, las horas de las transacciones conservan su zona horaria, se aceptan comas decimales y las transacciones se pueden exportar a CSV desde la página de transacciones. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.6',
    de_DE:
      'Sitzungen enden nicht mehr nach 15 Minuten, das Wiederherstellen einer Sicherung bringt entfernte Transaktionen zurück, Transaktionszeiten behalten ihre Zeitzone, Dezimalkommas werden akzeptiert und Transaktionen lassen sich auf der Transaktionsseite als CSV exportieren. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.6',
    pl_PL:
      'Sesje nie kończą się już po 15 minutach, przywracanie kopii zapasowej przywraca usunięte transakcje, czasy transakcji zachowują strefę czasową, akceptowane są przecinki dziesiętne, a transakcje można wyeksportować do CSV na stronie transakcji. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.6',
    fr_FR:
      "Les sessions ne se terminent plus après 15 minutes, la restauration d'une sauvegarde rétablit les transactions supprimées, les heures des transactions conservent leur fuseau horaire, les virgules décimales sont acceptées et les transactions peuvent être exportées en CSV depuis la page des transactions. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.6",
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
