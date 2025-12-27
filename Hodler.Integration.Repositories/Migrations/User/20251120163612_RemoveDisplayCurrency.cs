#nullable disable

using Hodler.Domain.Shared.Models;
using Microsoft.EntityFrameworkCore.Migrations;

namespace Hodler.Integration.Repositories.Migrations.User
{
    /// <inheritdoc />
    public partial class RemoveDisplayCurrency : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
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
                defaultValue: FiatCurrency.UsDollar.Id);
        }
    }
}