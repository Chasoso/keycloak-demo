<#macro emailLayout title subtitle="" buttonLabel="" buttonUrl="" footerNote="">
<#assign emailDir = (ltr)?then('ltr', 'rtl')>
<!DOCTYPE html>
<html lang="${locale.language}" dir="${emailDir}">
<head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <title>${title}</title>
</head>
<body style="margin:0;padding:0;background-color:#f3f4f6;color:#3f3f46;font-family:system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI','Noto Sans JP',sans-serif;-webkit-text-size-adjust:100%;text-size-adjust:100%;">
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="border-collapse:collapse;background-color:#f3f4f6;width:100%;">
    <tr>
        <td align="center" style="padding:32px 16px;">
            <table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="border-collapse:collapse;max-width:600px;width:100%;">
                <tr>
                    <td style="background-color:#ffffff;border:1px solid #dcdfe4;border-radius:24px;box-shadow:0 8px 24px rgba(15,23,42,0.04);padding:32px 28px;">
                        <div style="font-size:12px;line-height:1.4;letter-spacing:0.14em;text-transform:uppercase;color:#8f9399;margin:0 0 12px 0;">
                            ${realmName}
                        </div>
                        <h1 style="margin:0;font-size:24px;line-height:1.35;font-weight:700;color:#2f3033;letter-spacing:-0.02em;">
                            ${title}
                        </h1>
                        <#if subtitle?has_content>
                            <p style="margin:12px 0 0 0;font-size:15px;line-height:1.8;color:#8f9399;">
                                ${subtitle}
                            </p>
                        </#if>

                        <div style="margin-top:28px;font-size:15px;line-height:1.9;color:#3f3f46;">
                            <#nested>
                        </div>

                        <#if buttonLabel?has_content && buttonUrl?has_content>
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" style="border-collapse:collapse;width:100%;margin-top:28px;">
                                <tr>
                                    <td align="center">
                                        <a href="${buttonUrl}"
                                           style="display:inline-block;min-width:220px;padding:14px 24px;border-radius:999px;background-color:#555557;color:#ffffff;font-size:14px;line-height:1.2;font-weight:700;text-decoration:none;">
                                            ${buttonLabel}
                                        </a>
                                    </td>
                                </tr>
                            </table>
                        </#if>

                        <#if footerNote?has_content>
                            <div style="margin-top:28px;padding:14px 16px;border:1px solid #eceef2;border-radius:16px;background-color:#f8fafc;font-size:13px;line-height:1.8;color:#8f9399;">
                                ${footerNote}
                            </div>
                        </#if>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
</html>
</#macro>
