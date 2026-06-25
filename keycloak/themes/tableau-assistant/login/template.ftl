<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false>
<!DOCTYPE html>
<html class="${properties.kcHtmlClass!}" lang="${lang}"<#if realm.internationalizationEnabled> dir="${(locale.rtl)?then('rtl','ltr')}"</#if>>
<head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
    <meta name="color-scheme" content="light${darkMode?then(' dark', '')}">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <#if properties.meta?has_content>
        <#list properties.meta?split(' ') as meta>
            <meta name="${meta?split('==')[0]}" content="${meta?split('==')[1]}"/>
        </#list>
    </#if>

    <title>${title!}</title>
    <link rel="icon" href="${url.resourcesPath}/img/favicon.ico" />

    <#if properties.stylesCommon?has_content>
        <#list properties.stylesCommon?split(' ') as style>
            <link href="${url.resourcesCommonPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>
    <#if properties.styles?has_content>
        <#list properties.styles?split(' ') as style>
            <link href="${url.resourcesPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>

    <script type="importmap">
        {
            "imports": {
                "rfc4648": "${url.resourcesCommonPath}/vendor/rfc4648/rfc4648.js"
            }
        }
    </script>

    <#if darkMode>
        <script type="module" async blocking="render">
            <#outputformat "JavaScript">
            const DARK_MODE_CLASS = ${properties.kcDarkModeClass?c};
            const mediaQuery = window.matchMedia("(prefers-color-scheme: dark)");

            updateDarkMode(mediaQuery.matches);
            mediaQuery.addEventListener("change", (event) => updateDarkMode(event.matches));

            function updateDarkMode(isEnabled) {
              const { classList } = document.documentElement;

              if (isEnabled) {
                classList.add(DARK_MODE_CLASS);
              } else {
                classList.remove(DARK_MODE_CLASS);
              }
            }
            </#outputformat>
        </script>
    </#if>

    <#if properties.scripts?has_content>
        <#list properties.scripts?split(' ') as script>
            <script src="${url.resourcesPath}/${script}" type="text/javascript"></script>
        </#list>
    </#if>
    <#if scripts??>
        <#list scripts as script>
            <script src="${script}" type="text/javascript"></script>
        </#list>
    </#if>

    <script type="module" src="${url.resourcesPath}/js/passwordVisibility.js"></script>
    <script type="module">
        <#outputformat "JavaScript">
        import { startSessionPolling } from ${(url.resourcesPath + "/js/authChecker.js")?c};

        startSessionPolling(${url.ssoLoginInOtherTabsUrl?c});
        </#outputformat>
    </script>
    <script type="module">
        document.addEventListener("click", (event) => {
            const link = event.target.closest("a[data-once-link]");

            if (!link) {
                return;
            }

            if (link.getAttribute("aria-disabled") === "true") {
                event.preventDefault();
                return;
            }

            const { disabledClass } = link.dataset;

            if (disabledClass) {
                link.classList.add(...disabledClass.trim().split(/\s+/));
            }

            link.setAttribute("role", "link");
            link.setAttribute("aria-disabled", "true");
        });
    </script>
    <#if authenticationSession??>
        <script type="module">
            <#outputformat "JavaScript">
            import { checkAuthSession } from ${(url.resourcesPath + "/js/authChecker.js")?c};

            checkAuthSession(${authenticationSession.authSessionIdHash?c});
            </#outputformat>
        </script>
    </#if>
</head>

<body id="keycloak-bg" class="${properties.kcBodyClass!} ta-body" data-page-id="login-${pageId}">
<div class="ta-page">
    <main class="ta-card" aria-labelledby="ta-page-title">
        <header class="ta-brand">
            <div class="ta-brand-kicker">
                ${kcSanitize(realm.displayNameHtml!realm.name)?no_esc}
            </div>
            <h1 class="ta-title" id="ta-page-title">
                <#nested "header">
            </h1>
            <#assign taSubtitle = "">
            <#if pageId?contains("login")>
                <#assign taSubtitle = "サインインして続行してください。">
            <#elseif pageId?contains("register")>
                <#assign taSubtitle = "新しいアカウントを作成してください。">
            <#elseif pageId?contains("reset")>
                <#assign taSubtitle = "パスワードをリセットしてください。">
            <#elseif pageId?contains("update")>
                <#assign taSubtitle = "新しいパスワードを設定してください。">
            <#elseif pageId?contains("verify")>
                <#assign taSubtitle = "メールを確認して次へ進んでください。">
            </#if>
            <#if taSubtitle?has_content>
                <p class="ta-subtitle">${taSubtitle}</p>
            </#if>
        </header>

        <section class="ta-content">
            <#if displayRequiredFields>
                <div class="ta-required-note">
                    <span class="ta-required-mark">*</span> ${msg("requiredFields")}
                </div>
            </#if>

            <#if displayMessage && message?has_content && (message.type != 'warning' || !isAppInitiatedAction??)>
                <div class="ta-alert ta-alert--${(message.type = 'error')?then('danger', message.type)}" role="alert">
                    <div class="ta-alert__icon" aria-hidden="true">
                        <#if message.type = 'success'><span class="${properties.kcFeedbackSuccessIcon!}"></span></#if>
                        <#if message.type = 'warning'><span class="${properties.kcFeedbackWarningIcon!}"></span></#if>
                        <#if message.type = 'error'><span class="${properties.kcFeedbackErrorIcon!}"></span></#if>
                        <#if message.type = 'info'><span class="${properties.kcFeedbackInfoIcon!}"></span></#if>
                    </div>
                    <div class="ta-alert__title">${message.summary}</div>
                </div>
            </#if>

            <div class="ta-body-stack">
                <#nested "form">

                <#if auth?has_content && auth.showTryAnotherWayLink()>
                    <form id="kc-select-try-another-way-form" action="${url.loginAction}" method="post" novalidate="novalidate" class="ta-form ta-form--compact">
                        <input type="hidden" name="tryAnotherWay" value="on"/>
                        <button id="try-another-way"
                                class="ta-button ta-button--secondary ta-button--block"
                                type="button"
                                data-once-link
                                onclick="document.forms['kc-select-try-another-way-form'].requestSubmit()">
                            ${msg("doTryAnotherWay")}
                        </button>
                    </form>
                </#if>
            </div>

            <div class="ta-footer">
                <#nested "socialProviders">
                <#if displayInfo>
                    <div id="kc-info" class="ta-info">
                        <div id="kc-info-wrapper" class="ta-info__content">
                            <#nested "info">
                        </div>
                    </div>
                </#if>
            </div>
        </section>
    </main>
</div>
</body>
</html>
</#macro>
