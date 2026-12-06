import { defineRailway, github, postgres, project, redis, service } from "railway/iac";

// Railway Infrastructure as Code (the replacement for railway.json /
// railway.toml). Apply it with:
//
//   npm install railway
//   railway login
//   railway link
//   railway config apply
//
// The API reads DATABASE_URL and REDIS_URL directly; when no JWT secret is
// configured it derives a stable signing key from the database credential.
export default defineRailway(() => {
  const database = postgres("hodler-db");
  const cache = redis("hodler-cache");

  const app = service("hodler", {
    source: github("upliftedrockband/Hodler", { branch: "main" }),
    healthcheck: "/health",
    env: {
      ASPNETCORE_ENVIRONMENT: "Production",
      DATABASE_URL: database.env.DATABASE_URL,
      REDIS_URL: cache.env.REDIS_URL,
    },
  });

  return project("hodler", {
    resources: [app, database, cache],
  });
});
