using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddBitcoinWalletBrand : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Brand",
                table: "BitcoinWallets",
                type: "text",
                nullable: true);

            // Wallets that still show their brand mark send it as the avatar icon today, so the
            // brand can be recovered from the existing column. Wallets already carrying a custom
            // avatar have no stored brand to backfill.
            migrationBuilder.Sql(
                """
                UPDATE "BitcoinWallets"
                SET "Brand" = "AvatarIcon"
                WHERE "AvatarIcon" LIKE 'brand:%';
                """
            );
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Brand",
                table: "BitcoinWallets");
        }
    }
}
