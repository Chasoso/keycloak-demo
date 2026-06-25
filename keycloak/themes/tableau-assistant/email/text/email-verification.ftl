<#ftl output_format="plainText">
${msg("emailVerificationSubject")}
${msg("tableauAssistantEmailVerificationBodyIntro", realmName)}
${msg("tableauAssistantEmailVerificationBodyDetail")}
${link}
${msg("tableauAssistantEmailVerificationExpires", linkExpirationFormatter(linkExpiration))}
${msg("tableauAssistantEmailVerificationIgnore")}
