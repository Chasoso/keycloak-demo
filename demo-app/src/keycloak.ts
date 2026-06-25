import Keycloak from "keycloak-js";

const keycloakUrl = import.meta.env.VITE_KEYCLOAK_URL ?? "http://localhost:8080";
const realm = import.meta.env.VITE_KEYCLOAK_REALM ?? "demo";
const clientId = import.meta.env.VITE_KEYCLOAK_CLIENT_ID ?? "demo-app";

export const keycloak = new Keycloak({
  url: keycloakUrl,
  realm,
  clientId,
});

export const keycloakConfig = {
  url: keycloakUrl,
  realm,
  clientId,
} as const;

let initPromise: Promise<boolean> | null = null;

export function initializeKeycloak() {
  if (!initPromise) {
    initPromise = keycloak
      .init({
        onLoad: "check-sso",
        pkceMethod: "S256",
        responseMode: "query",
        checkLoginIframe: false,
      })
      .catch((error) => {
        initPromise = null;
        throw error;
      });
  }

  return initPromise;
}
