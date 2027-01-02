using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Hodler.Integration.Repositories.Migrations.Portfolio
{
    /// <inheritdoc />
    public partial class AddUniquePortfolioPerUser : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // A concurrent first sign-in used to create several portfolios for one
            // user. Merge every duplicate into the oldest profile for its user before
            // enforcing uniqueness: move child rows across, drop exchange connections
            // that would collide on (PortfolioId, ExchangeNameId), then remove the
            // duplicate portfolio rows.
            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId", "UserId",
                           FIRST_VALUE("PortfolioId") OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS "CanonicalPortfolioId"
                    FROM "Portfolios"
                ),
                mapping AS (
                    SELECT "PortfolioId" AS "OldPortfolioId", "CanonicalPortfolioId"
                    FROM ranked
                    WHERE "PortfolioId" <> "CanonicalPortfolioId"
                )
                UPDATE "Transactions" AS t
                SET "PortfolioId" = m."CanonicalPortfolioId"
                FROM mapping AS m
                WHERE t."PortfolioId" = m."OldPortfolioId";
                """
            );

            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId", "UserId",
                           FIRST_VALUE("PortfolioId") OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS "CanonicalPortfolioId"
                    FROM "Portfolios"
                ),
                mapping AS (
                    SELECT "PortfolioId" AS "OldPortfolioId", "CanonicalPortfolioId"
                    FROM ranked
                    WHERE "PortfolioId" <> "CanonicalPortfolioId"
                )
                UPDATE "BitcoinWallets" AS w
                SET "PortfolioId" = m."CanonicalPortfolioId"
                FROM mapping AS m
                WHERE w."PortfolioId" = m."OldPortfolioId";
                """
            );

            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId", "UserId",
                           FIRST_VALUE("PortfolioId") OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS "CanonicalPortfolioId"
                    FROM "Portfolios"
                ),
                mapping AS (
                    SELECT "PortfolioId" AS "OldPortfolioId", "CanonicalPortfolioId"
                    FROM ranked
                    WHERE "PortfolioId" <> "CanonicalPortfolioId"
                )
                UPDATE "BlockchainTransactions" AS bt
                SET "PortfolioId" = m."CanonicalPortfolioId"
                FROM mapping AS m
                WHERE bt."PortfolioId" = m."OldPortfolioId";
                """
            );

            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId", "UserId",
                           FIRST_VALUE("PortfolioId") OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS "CanonicalPortfolioId"
                    FROM "Portfolios"
                ),
                mapping AS (
                    SELECT "PortfolioId" AS "OldPortfolioId", "CanonicalPortfolioId"
                    FROM ranked
                    WHERE "PortfolioId" <> "CanonicalPortfolioId"
                ),
                exchanges AS (
                    SELECT ce."ConnectedExchangeId",
                           ROW_NUMBER() OVER (
                               PARTITION BY COALESCE(m."CanonicalPortfolioId", ce."PortfolioId"),
                                            ce."ExchangeNameId"
                               ORDER BY (ce."PortfolioId" = COALESCE(m."CanonicalPortfolioId", ce."PortfolioId")) DESC,
                                        ce."ConnectedSince",
                                        ce."ConnectedExchangeId"
                           ) AS rn
                    FROM "ConnectedExchanges" AS ce
                    LEFT JOIN mapping AS m ON m."OldPortfolioId" = ce."PortfolioId"
                )
                DELETE FROM "ConnectedExchanges" AS ce
                USING exchanges AS e
                WHERE ce."ConnectedExchangeId" = e."ConnectedExchangeId"
                  AND e.rn > 1;
                """
            );

            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId", "UserId",
                           FIRST_VALUE("PortfolioId") OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS "CanonicalPortfolioId"
                    FROM "Portfolios"
                ),
                mapping AS (
                    SELECT "PortfolioId" AS "OldPortfolioId", "CanonicalPortfolioId"
                    FROM ranked
                    WHERE "PortfolioId" <> "CanonicalPortfolioId"
                )
                UPDATE "ConnectedExchanges" AS ce
                SET "PortfolioId" = m."CanonicalPortfolioId"
                FROM mapping AS m
                WHERE ce."PortfolioId" = m."OldPortfolioId";
                """
            );

            migrationBuilder.Sql(
                """
                WITH ranked AS (
                    SELECT "PortfolioId",
                           ROW_NUMBER() OVER (
                               PARTITION BY "UserId"
                               ORDER BY "CreatedAt", "PortfolioId"
                           ) AS rn
                    FROM "Portfolios"
                )
                DELETE FROM "Portfolios" AS p
                USING ranked AS r
                WHERE p."PortfolioId" = r."PortfolioId"
                  AND r.rn > 1;
                """
            );

            migrationBuilder.CreateIndex(
                name: "IX_Portfolios_UserId",
                table: "Portfolios",
                column: "UserId",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Portfolios_UserId",
                table: "Portfolios");
        }
    }
}
