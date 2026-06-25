<#ftl output_format="plainText">
${msg("passwordResetSubject")}
${msg("tableauAssistantEmailPasswordResetBodyIntro", realmName)}
${msg("tableauAssistantEmailPasswordResetBodyDetail")}
${link}
${msg("tableauAssistantEmailPasswordResetExpires", linkExpirationFormatter(linkExpiration))}
${msg("tableauAssistantEmailPasswordResetIgnore")}
