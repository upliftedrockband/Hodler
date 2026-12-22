import { VersionInfo, IMPOSSIBLE } from '@start9labs/start-sdk'

export const current = VersionInfo.of({
  version: '1.2.1:0',
  releaseNotes: {
    en_US:
      'Wallet sync failures are now shown with a retry and explanation, and wallets no longer disappear when added during another import. Invalid addresses are rejected. The default Esplora provider is now mempool.space. Installs upgraded from 1.2.0 keep their saved Blockstream Esplora URL. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.1',
    es_ES:
      'Los errores de sincronización de carteras ahora se muestran con reintento y explicación, y las carteras ya no desaparecen al añadirse durante otra importación. Las direcciones no válidas se rechazan. El proveedor Esplora predeterminado ahora es mempool.space. Las instalaciones actualizadas desde 1.2.0 conservan su URL de Blockstream Esplora guardada. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.1',
    de_DE:
      'Fehler bei der Wallet-Synchronisierung werden jetzt mit Wiederholen-Option und Erklärung angezeigt, und Wallets verschwinden nicht mehr, wenn sie während eines anderen Imports hinzugefügt werden. Ungültige Adressen werden abgelehnt. Der Standard-Esplora-Anbieter ist jetzt mempool.space. Installationen, die von 1.2.0 aktualisiert wurden, behalten ihre gespeicherte Blockstream-Esplora-URL. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.1',
    pl_PL:
      'Błędy synchronizacji portfeli są teraz wyświetlane z możliwością ponowienia i wyjaśnieniem, a portfele nie znikają już, gdy zostaną dodane podczas innego importu. Nieprawidłowe adresy są odrzucane. Domyślnym dostawcą Esplora jest teraz mempool.space. Instalacje zaktualizowane z 1.2.0 zachowują zapisany adres Blockstream Esplora. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.1',
    fr_FR:
      "Les échecs de synchronisation des portefeuilles sont désormais affichés avec une action Réessayer et une explication, et les portefeuilles ne disparaissent plus lorsqu'ils sont ajoutés pendant un autre import. Les adresses invalides sont rejetées. Le fournisseur Esplora par défaut est désormais mempool.space. Les installations mises à jour depuis 1.2.0 conservent leur URL Blockstream Esplora enregistrée. https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.1",
  },
  migrations: {
    up: async ({ effects }) => {},
    down: IMPOSSIBLE,
  },
})
