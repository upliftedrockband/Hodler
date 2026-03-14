#nullable disable

using Microsoft.EntityFrameworkCore.Migrations;

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class NormalizeTransactionFiatValue : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FiatCurrency",
                table: "Transactions");

            migrationBuilder.RenameColumn(
                name: "MarketPrice",
                table: "Transactions",
                newName: "MarketPriceInUsd");

            migrationBuilder.RenameColumn(
                name: "FiatAmount",
                table: "Transactions",
                newName: "FiatAmountInUsd");

            migrationBuilder.RenameIndex(
                name: "IX_Transactions_Timestamp_PortfolioId_Type_FiatAmount_BtcAmount",
                table: "Transactions",
                newName: "IX_Transactions_Timestamp_PortfolioId_Type_FiatAmountInUsd_Btc~");

            migrationBuilder.AddColumn<decimal>(
                name: "FiatAmountInDisplayCurrency",
                table: "Transactions",
                type: "numeric",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FiatAmountInDisplayCurrency",
                table: "Transactions");

            migrationBuilder.RenameColumn(
                name: "MarketPriceInUsd",
                table: "Transactions",
                newName: "MarketPrice");

            migrationBuilder.RenameColumn(
                name: "FiatAmountInUsd",
                table: "Transactions",
                newName: "FiatAmount");

            migrationBuilder.RenameIndex(
                name: "IX_Transactions_Timestamp_PortfolioId_Type_FiatAmountInUsd_Btc~",
                table: "Transactions",
                newName: "IX_Transactions_Timestamp_PortfolioId_Type_FiatAmount_BtcAmount");

            migrationBuilder.AddColumn<int>(
                name: "FiatCurrency",
                table: "Transactions",
                type: "integer",
                nullable: false,
                defaultValue: 0);
        }
    }
}