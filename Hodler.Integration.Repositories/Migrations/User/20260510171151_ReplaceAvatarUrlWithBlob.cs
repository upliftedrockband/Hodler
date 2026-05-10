using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.User
{
    /// <inheritdoc />
    public partial class ReplaceAvatarUrlWithBlob : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "AvatarUrl",
                table: "UserSettings");

            migrationBuilder.AddColumn<byte[]>(
                name: "AvatarBlob",
                table: "UserSettings",
                type: "bytea",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "AvatarContentType",
                table: "UserSettings",
                type: "text",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "AvatarContentType",
                table: "UserSettings");

            migrationBuilder.DropColumn(
                name: "AvatarBlob",
                table: "UserSettings");

            migrationBuilder.AddColumn<string>(
                name: "AvatarUrl",
                table: "UserSettings",
                type: "text",
                nullable: true);
        }
    }
}
