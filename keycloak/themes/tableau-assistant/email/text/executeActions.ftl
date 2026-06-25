<#ftl output_format="plainText">
<#assign requiredActionsText><#if requiredActions??><#list requiredActions><#items as reqActionItem>${msg("requiredAction.${reqActionItem}")}<#sep>、</#sep></#items></#list></#if></#assign>

${msg("executeActionsSubject")}
${msg("tableauAssistantEmailExecuteActionsBodyIntro", realmName)}
${msg("tableauAssistantEmailExecuteActionsBodyDetail")}
<#if requiredActionsText?has_content>${msg("tableauAssistantEmailRequiredActionsLabel")}: ${requiredActionsText}</#if>
${link}
${msg("tableauAssistantEmailExecuteActionsExpires", linkExpirationFormatter(linkExpiration))}
