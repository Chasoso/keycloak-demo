<#import "template.ftl" as layout>
<@layout.emailLayout
    title=msg("tableauAssistantEmailUpdateConfirmationTitle")
    subtitle=msg("tableauAssistantEmailUpdateConfirmationSubtitle")
    buttonLabel=msg("tableauAssistantEmailUpdateConfirmationButton")
    buttonUrl=link
    footerNote=msg("tableauAssistantEmailCommonFooterNote")>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailUpdateConfirmationBodyIntro", realmName)}</p>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailUpdateConfirmationBodyDetail")}</p>
    <p style="margin:0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailUpdateConfirmationExpires", linkExpirationFormatter(linkExpiration))}</p>
    <p style="margin:16px 0 0 0;color:#8f9399;font-size:13px;">${msg("tableauAssistantEmailUpdateConfirmationIgnore")}</p>
</@layout.emailLayout>
