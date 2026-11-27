using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddInvestmentFieldsToBlockchainTransaction : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<decimal>(
                name: "FiatAmountInDisplayCurrency",
                table: "BlockchainTransactions",
                type: "numeric",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "SourceIdentifier",
                table: "BlockchainTransactions",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "SourceName",
                table: "BlockchainTransactions",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "SourceType",
                table: "BlockchainTransactions",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "TransactionId",
                table: "BlockchainTransactions",
                type: "uuid",
                nullable: false,
                defaultValueSql: "gen_random_uuid()");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FiatAmountInDisplayCurrency",
                table: "BlockchainTransactions");

            migrationBuilder.DropColumn(
                name: "SourceIdentifier",
                table: "BlockchainTransactions");

            migrationBuilder.DropColumn(
                name: "SourceName",
                table: "BlockchainTransactions");

            migrationBuilder.DropColumn(
                name: "SourceType",
                table: "BlockchainTransactions");

            migrationBuilder.DropColumn(
                name: "TransactionId",
                table: "BlockchainTransactions");
        }
    }
}
