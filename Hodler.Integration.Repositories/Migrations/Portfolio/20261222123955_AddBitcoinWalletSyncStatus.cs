using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddBitcoinWalletSyncStatus : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // xmin is PostgreSQL's built-in system column; it is mapped as a concurrency
            // token in the model but must not be created or dropped by a migration.
            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "LastSyncFailedAt",
                table: "BitcoinWallets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastSyncFailureCode",
                table: "BitcoinWallets",
                type: "text",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "LastSyncFailedAt",
                table: "BitcoinWallets");

            migrationBuilder.DropColumn(
                name: "LastSyncFailureCode",
                table: "BitcoinWallets");
        }
    }
}
