using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class RemoveBitcoinWalletAddress : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // The previous migration already copied Address into Addresses. Re-run
            // the backfill defensively so no wallet can lose its only address when
            // the legacy column is dropped.
            migrationBuilder.Sql(
                """UPDATE "BitcoinWallets" SET "Addresses" = ARRAY["Address"] WHERE "Addresses" IS NULL OR cardinality("Addresses") = 0;"""
            );

            migrationBuilder.DropIndex(
                name: "IX_BitcoinWallets_Address",
                table: "BitcoinWallets");

            migrationBuilder.DropColumn(
                name: "Address",
                table: "BitcoinWallets");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Address",
                table: "BitcoinWallets",
                type: "text",
                nullable: true);

            // Restore the primary address so the unique index can be recreated.
            migrationBuilder.Sql(
                """UPDATE "BitcoinWallets" SET "Address" = "Addresses"[1] WHERE "Address" IS NULL;"""
            );

            migrationBuilder.AlterColumn<string>(
                name: "Address",
                table: "BitcoinWallets",
                type: "text",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text",
                oldNullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_BitcoinWallets_Address",
                table: "BitcoinWallets",
                column: "Address",
                unique: true);
        }
    }
}
