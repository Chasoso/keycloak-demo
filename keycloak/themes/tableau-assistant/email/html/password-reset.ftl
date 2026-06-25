<#import "template.ftl" as layout>
<@layout.emailLayout
    title=msg("passwordResetSubject")
    subtitle=msg("tableauAssistantEmailPasswordResetSubtitle")
    buttonLabel=msg("tableauAssistantEmailResetButton")
    buttonUrl=link
    footerNote=msg("tableauAssistantEmailCommonFooterNote")>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailPasswordResetBodyIntro", realmName)}</p>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailPasswordResetBodyDetail")}</p>
    <p style="margin:0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailPasswordResetExpires", linkExpirationFormatter(linkExpiration))}</p>
    <p style="margin:16px 0 0 0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailPasswordResetIgnore")}</p>
</@layout.emailLayout>
