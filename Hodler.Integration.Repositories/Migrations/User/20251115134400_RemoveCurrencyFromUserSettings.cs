using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.User
{
    /// <inheritdoc />
    public partial class RemoveCurrencyFromUserSettings : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Migrate existing currency preferences from UserSettings to Portfolios
            migrationBuilder.Sql(@"
                UPDATE ""Portfolios"" p
                SET ""DisplayCurrency"" = us.""Currency""
                FROM ""UserSettings"" us
                WHERE p.""UserId"" = us.""UserId""
            ");

            migrationBuilder.DropColumn(
                name: "Currency",
                table: "UserSettings");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "Currency",
                table: "UserSettings",
                type: "integer",
                nullable: false,
                defaultValue: 1);
        }
    }
}
