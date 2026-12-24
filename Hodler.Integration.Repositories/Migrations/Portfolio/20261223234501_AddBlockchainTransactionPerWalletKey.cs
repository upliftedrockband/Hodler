using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddBlockchainTransactionPerWalletKey : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropPrimaryKey(
                name: "PK_BlockchainTransactions",
                table: "BlockchainTransactions");

            migrationBuilder.DropIndex(
                name: "IX_BlockchainTransactions_BitcoinWalletId",
                table: "BlockchainTransactions");

            migrationBuilder.AddPrimaryKey(
                name: "PK_BlockchainTransactions",
                table: "BlockchainTransactions",
                columns: new[] { "BitcoinWalletId", "TransactionHash" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropPrimaryKey(
                name: "PK_BlockchainTransactions",
                table: "BlockchainTransactions");

            migrationBuilder.AddPrimaryKey(
                name: "PK_BlockchainTransactions",
                table: "BlockchainTransactions",
                column: "TransactionHash");

            migrationBuilder.CreateIndex(
                name: "IX_BlockchainTransactions_BitcoinWalletId",
                table: "BlockchainTransactions",
                column: "BitcoinWalletId");
        }
    }
}
