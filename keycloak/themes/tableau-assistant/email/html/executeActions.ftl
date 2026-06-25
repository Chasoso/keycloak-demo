<#outputformat "plainText">
<#assign requiredActionsText><#if requiredActions??><#list requiredActions><#items as reqActionItem>${msg("requiredAction.${reqActionItem}")}<#sep>、</#sep></#items></#list></#if></#assign>
</#outputformat>

<#import "template.ftl" as layout>
<@layout.emailLayout
    title=msg("executeActionsSubject")
    subtitle=msg("tableauAssistantEmailExecuteActionsSubtitle")
    buttonLabel=msg("tableauAssistantEmailContinueButton")
    buttonUrl=link
    footerNote=msg("tableauAssistantEmailCommonFooterNote")>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailExecuteActionsBodyIntro", realmName)}</p>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailExecuteActionsBodyDetail")}</p>
    <#if requiredActionsText?has_content>
        <div style="margin:18px 0 0 0;padding:14px 16px;border:1px solid #eceef2;border-radius:16px;background-color:#f8fafc;font-size:14px;line-height:1.8;color:#3f3f46;">
            <div style="font-size:12px;line-height:1.4;letter-spacing:0.08em;text-transform:uppercase;color:#8f9399;margin:0 0 4px 0;">
                ${msg("tableauAssistantEmailRequiredActionsLabel")}
            </div>
            <div>${requiredActionsText}</div>
        </div>
    </#if>
    <p style="margin:16px 0 0 0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailExecuteActionsExpires", linkExpirationFormatter(linkExpiration))}</p>
</@layout.emailLayout>
