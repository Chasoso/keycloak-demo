<#ftl output_format="plainText">
${msg("tableauAssistantEmailUpdateConfirmationTitle")}
${msg("tableauAssistantEmailUpdateConfirmationBodyIntro", realmName)}
${msg("tableauAssistantEmailUpdateConfirmationBodyDetail")}
${link}
${msg("tableauAssistantEmailUpdateConfirmationExpires", linkExpirationFormatter(linkExpiration))}
${msg("tableauAssistantEmailUpdateConfirmationIgnore")}
