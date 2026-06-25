<#import "template.ftl" as layout>
<@layout.emailLayout
    title=msg("tableauAssistantEmailTestTitle")
    subtitle=msg("tableauAssistantEmailCommonSubtitle")
    footerNote=msg("tableauAssistantEmailCommonFooterNote")>
    <p style="margin:0 0 14px 0;">${msg("tableauAssistantEmailTestBodyIntro", realmName)}</p>
    <p style="margin:0;">${msg("tableauAssistantEmailTestBodyDetail")}</p>
</@layout.emailLayout>
