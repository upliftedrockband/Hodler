using System.Collections.Generic;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddBitcoinWalletAddresses : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<List<string>>(
                name: "Addresses",
                table: "BitcoinWallets",
                type: "text[]",
                nullable: false,
                defaultValueSql: "ARRAY[]::text[]");

            // Existing wallets only stored their primary address. Seed the new
            // address set so history sync keeps working after the upgrade.
            migrationBuilder.Sql(
                """UPDATE "BitcoinWallets" SET "Addresses" = ARRAY["Address"] WHERE cardinality("Addresses") = 0;"""
            );

            migrationBuilder.Sql(
                """ALTER TABLE "BitcoinWallets" ALTER COLUMN "Addresses" DROP DEFAULT;"""
            );
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Addresses",
                table: "BitcoinWallets");
        }
    }
}
