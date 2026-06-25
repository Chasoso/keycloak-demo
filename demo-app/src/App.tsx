import { useEffect, useMemo, useState } from "react";
import { initializeKeycloak, keycloak, keycloakConfig } from "./keycloak";

type AppError = string | null;

function previewToken(token?: string | null) {
  if (!token) {
    return "n/a";
  }

  if (token.length <= 48) {
    return token;
  }

  return `${token.slice(0, 24)}...${token.slice(-16)}`;
}

function prettyJson(value: unknown) {
  if (value == null) {
    return "n/a";
  }

  return JSON.stringify(value, null, 2);
}

export default function App() {
  const redirectUri = `${window.location.origin}/`;
  const accountConsoleUrl = `${keycloakConfig.url}/realms/${keycloakConfig.realm}/account/`;

  const [isReady, setIsReady] = useState(false);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [refreshStatus, setRefreshStatus] = useState<string | null>(null);
  const [error, setError] = useState<AppError>(null);
  const [userInfo, setUserInfo] = useState<Record<string, unknown> | null>(null);
  const [lastUpdatedAt, setLastUpdatedAt] = useState<string | null>(null);
  const [authNonce, setAuthNonce] = useState(0);

  useEffect(() => {
    let mounted = true;

    const init = async () => {
      try {
        const authenticated = await initializeKeycloak();

        if (!mounted) {
          return;
        }

        setIsAuthenticated(authenticated);
        setIsReady(true);
        setError(null);
        setAuthNonce((current) => current + 1);
      } catch (cause) {
        if (!mounted) {
          return;
        }

        setError(cause instanceof Error ? cause.message : String(cause));
        setIsReady(true);
      }
    };

    void init();

    return () => {
      mounted = false;
    };
  }, []);

  useEffect(() => {
    const loadUserInfo = async () => {
      if (!isAuthenticated) {
        setUserInfo(null);
        return;
      }

      try {
        const info = await keycloak.loadUserInfo();
        setUserInfo(info as Record<string, unknown>);
        setLastUpdatedAt(new Date().toLocaleString("ja-JP"));
      } catch (cause) {
        setError(cause instanceof Error ? cause.message : String(cause));
      }
    };

    void loadUserInfo();
  }, [isAuthenticated, authNonce]);

  const realmRoles = useMemo(() => {
    return keycloak.tokenParsed?.realm_access?.roles ?? [];
  }, [authNonce, isAuthenticated]);

  const handleLogin = async () => {
    try {
      setError(null);
      await keycloak.login({ redirectUri });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : String(cause));
    }
  };

  const handleRegister = async () => {
    try {
      setError(null);
      await keycloak.register({ redirectUri });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : String(cause));
    }
  };

  const handleLogout = async () => {
    try {
      setError(null);
      await keycloak.logout({ redirectUri });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : String(cause));
    }
  };

  const handleRefresh = async () => {
    try {
      setRefreshStatus("トークンを更新中...");
      const refreshed = await keycloak.updateToken(30);
      setRefreshStatus(refreshed ? "トークンを更新しました。" : "すでに最新です。");
      setAuthNonce((current) => current + 1);
      setLastUpdatedAt(new Date().toLocaleString("ja-JP"));
      setError(null);
    } catch (cause) {
      setRefreshStatus(null);
      setError(cause instanceof Error ? cause.message : String(cause));
    }
  };

  const handleAia = async (action: "UPDATE_PROFILE" | "UPDATE_EMAIL" | "UPDATE_PASSWORD" | "CONFIGURE_TOTP") => {
    try {
      setError(null);
      await keycloak.login({
        action,
        redirectUri,
      });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : String(cause));
    }
  };

  const claims = {
    subject: keycloak.tokenParsed?.sub ?? "",
    username: keycloak.tokenParsed?.preferred_username ?? keycloak.tokenParsed?.email ?? "",
    email: keycloak.tokenParsed?.email ?? "",
    emailVerified: keycloak.tokenParsed?.email_verified ?? false,
    givenName: keycloak.tokenParsed?.given_name ?? "",
    familyName: keycloak.tokenParsed?.family_name ?? "",
    preferredUsername: keycloak.tokenParsed?.preferred_username ?? "",
    locale: keycloak.tokenParsed?.locale ?? "",
  };

  return (
    <main className="shell">
      <section className="hero">
        <div>
          <p className="eyebrow">Keycloak local validation</p>
          <h1>PKCE demo app</h1>
          <p className="lead">
            React + Vite + TypeScript + keycloak-js のサンプルです。Authorization Code Flow + PKCE でログインし、トークンの claims と
            UserInfo を確認できます。
          </p>
        </div>

        <div className="status-card">
          <div>
            <span className="label">Keycloak</span>
            <strong>{keycloakConfig.url}</strong>
          </div>
          <div>
            <span className="label">Realm</span>
            <strong>{keycloakConfig.realm}</strong>
          </div>
          <div>
            <span className="label">Client</span>
            <strong>{keycloakConfig.clientId}</strong>
          </div>
          <div>
            <span className={`badge ${isAuthenticated ? "badge-success" : "badge-muted"}`}>
              {isReady ? (isAuthenticated ? "Authenticated" : "Not authenticated") : "Initializing..."}
            </span>
          </div>
        </div>
      </section>

      {error ? <div className="alert alert-error">Error: {error}</div> : null}
      {refreshStatus ? <div className="alert">{refreshStatus}</div> : null}

      <section className="panel actions">
        <h2>Actions</h2>
        <div className="button-row">
          <button type="button" onClick={() => void handleLogin()} disabled={!isReady}>
            Login
          </button>
          <button type="button" onClick={() => void handleRegister()} disabled={!isReady}>
            Register
          </button>
          <button type="button" onClick={() => void handleRefresh()} disabled={!isReady || !isAuthenticated}>
            Refresh token
          </button>
          <button type="button" className="secondary" onClick={() => void handleLogout()} disabled={!isReady || !isAuthenticated}>
            Logout
          </button>
        </div>
        <h3>アカウント操作</h3>
        <div className="button-row">
          <button type="button" onClick={() => void handleAia("UPDATE_PROFILE")} disabled={!isReady || !isAuthenticated}>
            プロフィールを更新する
          </button>
          <button type="button" onClick={() => void handleAia("UPDATE_EMAIL")} disabled={!isReady || !isAuthenticated}>
            メールアドレスを変更する
          </button>
          <button type="button" onClick={() => void handleAia("UPDATE_PASSWORD")} disabled={!isReady || !isAuthenticated}>
            パスワードを変更する
          </button>
          <button type="button" onClick={() => void handleAia("CONFIGURE_TOTP")} disabled={!isReady || !isAuthenticated}>
            OTPを設定する
          </button>
        </div>
        <p className="muted">
          上記は Application Initiated Action です。demo-app から Keycloak の Required Action を開始します。
        </p>
        <h3>Account Console</h3>
        <ul className="links">
          {isAuthenticated ? (
            <li>
              <a href={accountConsoleUrl} target="_blank" rel="noreferrer">
                アカウント設定を開く
              </a>
            </li>
          ) : null}
          <li>
            Admin Console:{" "}
            <a href="http://localhost:8080" target="_blank" rel="noreferrer">
              http://localhost:8080
            </a>
          </li>
          <li>
            Mailpit:{" "}
            <a href="http://localhost:8025" target="_blank" rel="noreferrer">
              http://localhost:8025
            </a>
          </li>
          <li>パスワードリセットは Keycloak のログイン画面にある Forgot Password から確認してください。</li>
        </ul>
      </section>

      <section className="grid">
        <article className="panel">
          <h2>Token summary</h2>
          <p className="muted">Refresh Token は画面に表示しません。Access Token / ID Token は検証用の要約のみ表示します。</p>
          <dl className="kv">
            <div>
              <dt>Access token</dt>
              <dd>{previewToken(keycloak.token)}</dd>
            </div>
            <div>
              <dt>ID token</dt>
              <dd>{previewToken(keycloak.idToken)}</dd>
            </div>
            <div>
              <dt>Expires in</dt>
              <dd>{keycloak.tokenParsed?.exp ? `${Math.max(keycloak.tokenParsed.exp * 1000 - Date.now(), 0) / 1000 | 0}s` : "n/a"}</dd>
            </div>
            <div>
              <dt>Last updated</dt>
              <dd>{lastUpdatedAt ?? "n/a"}</dd>
            </div>
          </dl>
        </article>

        <article className="panel">
          <h2>User claims</h2>
          <dl className="kv">
            <div>
              <dt>Subject</dt>
              <dd>{claims.subject || "n/a"}</dd>
            </div>
            <div>
              <dt>Username</dt>
              <dd>{claims.username || "n/a"}</dd>
            </div>
            <div>
              <dt>Email</dt>
              <dd>{claims.email || "n/a"}</dd>
            </div>
            <div>
              <dt>Email verified</dt>
              <dd>{String(claims.emailVerified)}</dd>
            </div>
            <div>
              <dt>Given name</dt>
              <dd>{claims.givenName || "n/a"}</dd>
            </div>
            <div>
              <dt>Family name</dt>
              <dd>{claims.familyName || "n/a"}</dd>
            </div>
            <div>
              <dt>Preferred username</dt>
              <dd>{claims.preferredUsername || "n/a"}</dd>
            </div>
            <div>
              <dt>Locale</dt>
              <dd>{claims.locale || "n/a"}</dd>
            </div>
          </dl>
        </article>
      </section>

      <section className="grid">
        <article className="panel">
          <h2>Realm roles</h2>
          <pre>{prettyJson(realmRoles)}</pre>
        </article>

        <article className="panel">
          <h2>ID token claims</h2>
          <pre>{prettyJson(keycloak.idTokenParsed)}</pre>
        </article>
      </section>

      <section className="grid">
        <article className="panel">
          <h2>Access token claims</h2>
          <pre>{prettyJson(keycloak.tokenParsed)}</pre>
        </article>

        <article className="panel">
          <h2>UserInfo endpoint</h2>
          <pre>{prettyJson(userInfo)}</pre>
        </article>
      </section>
    </main>
  );
}
