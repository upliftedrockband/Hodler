using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class BackfillUnsyncedWalletFailureStatus : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Wallets created before sync failure fields were mapped never persisted their
            // failed import state; they would otherwise stay derived as "Syncing" forever.
            migrationBuilder.Sql(
                """
                UPDATE "BitcoinWallets"
                SET "LastSyncFailedAt" = NOW(),
                    "LastSyncFailureCode" = 'sync_interrupted'
                WHERE "LastSynced" IS NULL
                  AND "LastSyncFailedAt" IS NULL
                  AND "LastSyncFailureCode" IS NULL;
                """
            );
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(
                """
                UPDATE "BitcoinWallets"
                SET "LastSyncFailedAt" = NULL,
                    "LastSyncFailureCode" = NULL
                WHERE "LastSyncFailureCode" = 'sync_interrupted';
                """
            );
        }
    }
}
