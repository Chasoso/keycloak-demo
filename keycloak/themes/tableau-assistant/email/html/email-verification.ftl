<#import "template.ftl" as layout>
<@layout.emailLayout
    title=msg("emailVerificationSubject")
    subtitle=msg("tableauAssistantEmailVerificationSubtitle")
    buttonLabel=msg("tableauAssistantEmailVerifyButton")
    buttonUrl=link
    footerNote=msg("tableauAssistantEmailCommonFooterNote")>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailVerificationBodyIntro", realmName)}</p>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailVerificationBodyDetail")}</p>
    <p style="margin:0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailVerificationExpires", linkExpirationFormatter(linkExpiration))}</p>
    <p style="margin:16px 0 0 0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailVerificationIgnore")}</p>
</@layout.emailLayout>
