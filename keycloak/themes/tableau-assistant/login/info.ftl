<#import "template.ftl" as layout>

<@layout.registrationLayout displayInfo=true; section>
    <#if section = "header">
        ${msg("infoTitle")}
    <#elseif section = "form">
        <#assign appReturnUrl = "/">
        <#if client?? && client.attributes?? && client.attributes["app_return_url"]?? && client.attributes["app_return_url"]?has_content>
            <#assign appReturnUrl = client.attributes["app_return_url"]>
        <#elseif client?? && client.baseUrl?? && client.baseUrl?has_content>
            <#assign appReturnUrl = client.baseUrl>
        <#elseif properties.appReturnUrl?? && properties.appReturnUrl?has_content>
            <#assign appReturnUrl = properties.appReturnUrl>
        </#if>

        <#assign appReturnLabel = "アプリに戻る">
        <#if properties.appReturnLabel?? && properties.appReturnLabel?has_content>
            <#assign appReturnLabel = properties.appReturnLabel>
        </#if>

        <#if message??>
            <div class="ta-info-message" id="kc-info-message">
                <p class="instruction">${message.summary?no_esc}</p>
            </div>
        </#if>

        <div class="ta-info-actions">
            <a class="ta-button ta-button--primary ta-button--block" href="${appReturnUrl}">
                ${appReturnLabel}
            </a>
        </div>
    </#if>
</@layout.registrationLayout>
