<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('username','password') displayInfo=realm.password && realm.registrationAllowed && !registrationDisabled??; section>
    <#if section = "header">
        ${msg("loginAccountTitle")}
    <#elseif section = "form">
        <div id="kc-form" class="ta-form-shell">
            <div id="kc-form-wrapper">
                <#if realm.password>
                    <form id="kc-form-login"
                          class="ta-form"
                          onsubmit="login.disabled = true; return true;"
                          action="${url.loginAction}"
                          method="post"
                          novalidate="novalidate">

                        <#if auth?has_content && auth.showUsername() && !auth.showResetCredentials()>
                            <div class="ta-field">
                                <label for="kc-attempted-username" class="ta-label">
                                    <#if !realm.loginWithEmailAllowed>
                                        ${msg("username")}
                                    <#elseif !realm.registrationEmailAsUsername>
                                        ${msg("usernameOrEmail")}
                                    <#else>
                                        ${msg("email")}
                                    </#if>
                                </label>
                                <div class="ta-password-field ta-password-field--readonly" dir="ltr">
                                    <input id="kc-attempted-username"
                                           class="ta-input ta-input--readonly"
                                           value="${auth.attemptedUsername}"
                                           readonly
                                           aria-readonly="true">
                                    <button id="reset-login"
                                            class="ta-password-toggle"
                                            type="button"
                                            aria-label="${msg('restartLoginTooltip')}"
                                            onclick="location.href='${url.loginRestartFlowUrl}'">
                                        <i class="fas fa-sync-alt" aria-hidden="true"></i>
                                    </button>
                                </div>
                            </div>
                        <#else>
                            <div class="ta-field">
                                <label for="username" class="ta-label">
                                    <#if !realm.loginWithEmailAllowed>
                                        ${msg("username")}
                                    <#elseif !realm.registrationEmailAsUsername>
                                        ${msg("usernameOrEmail")}
                                    <#else>
                                        ${msg("email")}
                                    </#if>
                                </label>
                                <input tabindex="2"
                                       id="username"
                                       class="ta-input"
                                       name="username"
                                       value="${(login.username!'')}"
                                       type="text"
                                       autofocus
                                       autocomplete="${(enableWebAuthnConditionalUI?has_content)?then('username webauthn', 'username')}"
                                       aria-invalid="<#if messagesPerField.existsError('username','password')>true</#if>"
                                       dir="ltr" />
                                <#if messagesPerField.existsError('username','password')>
                                    <div id="input-error-username" class="ta-field-error" aria-live="polite">
                                        ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                                    </div>
                                </#if>
                            </div>
                        </#if>

                        <div class="ta-field">
                            <label for="password" class="ta-label">${msg("password")}</label>
                            <div class="ta-password-field" dir="ltr">
                                <input tabindex="3"
                                       id="password"
                                       class="ta-input"
                                       name="password"
                                       type="password"
                                       autocomplete="current-password"
                                       aria-invalid="<#if messagesPerField.existsError('username','password')>true</#if>" />
                                <button class="ta-password-toggle"
                                        type="button"
                                        aria-label="${msg('showPassword')}"
                                        aria-controls="password"
                                        data-password-toggle
                                        data-icon-show="fas fa-eye"
                                        data-icon-hide="fas fa-eye-slash"
                                        data-label-show="${msg('showPassword')}"
                                        data-label-hide="${msg('hidePassword')}">
                                    <i class="fas fa-eye" aria-hidden="true"></i>
                                </button>
                            </div>
                            <#if usernameHidden?? && messagesPerField.existsError('username','password')>
                                <div id="input-error" class="ta-field-error" aria-live="polite">
                                    ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                                </div>
                            </#if>
                        </div>

                        <div class="ta-row ta-row--between">
                            <#if realm.rememberMe && !usernameHidden??>
                                <label class="ta-checkbox">
                                    <#if login.rememberMe??>
                                        <input tabindex="5" id="rememberMe" name="rememberMe" type="checkbox" checked>
                                    <#else>
                                        <input tabindex="5" id="rememberMe" name="rememberMe" type="checkbox">
                                    </#if>
                                    <span>${msg("rememberMe")}</span>
                                </label>
                            </#if>

                            <#if realm.resetPasswordAllowed>
                                <a class="ta-link" tabindex="6" href="${url.loginResetCredentialsUrl}">
                                    ${msg("doForgotPassword")}
                                </a>
                            </#if>
                        </div>

                        <input type="hidden" id="id-hidden-input" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>/>

                        <div class="ta-actions">
                            <input tabindex="7"
                                   class="ta-button ta-button--primary ta-button--block"
                                   name="login"
                                   id="kc-login"
                                   type="submit"
                                   value="${msg("doLogIn")}" />
                        </div>
                    </form>
                </#if>
            </div>
        </div>
    <#elseif section = "socialProviders">
        <#if realm.password && social?? && social.providers?has_content>
            <div id="kc-social-providers" class="ta-social">
                <div class="ta-social__divider"></div>
                <h2 class="ta-social__title">${msg("identity-provider-login-label")}</h2>
                <ul class="ta-social__list <#if social.providers?size gt 3>ta-social__list--grid</#if>">
                    <#list social.providers as p>
                        <li class="ta-social__item">
                            <a data-once-link
                               data-disabled-class="${properties.kcFormSocialAccountListButtonDisabledClass!}"
                               id="social-${p.alias}"
                               class="ta-social__link"
                               href="${p.loginUrl}">
                                <#if p.iconClasses?has_content>
                                    <i class="${p.iconClasses!}" aria-hidden="true"></i>
                                </#if>
                                <span class="ta-social__name">${p.displayName!}</span>
                            </a>
                        </li>
                    </#list>
                </ul>
            </div>
        </#if>
    <#elseif section = "info">
        <#if realm.password && realm.registrationAllowed && !registrationDisabled??>
            <div id="kc-registration-container" class="ta-registration">
                <div id="kc-registration" class="ta-registration__content">
                    <span>${msg("noAccount")} <a class="ta-link" href="${url.registrationUrl}">${msg("doRegister")}</a></span>
                </div>
            </div>
        </#if>
    </#if>
</@layout.registrationLayout>
