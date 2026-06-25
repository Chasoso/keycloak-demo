param(
    [string]$KeycloakUrl = "http://localhost:8080",
    [string]$Realm = "master",
    [string]$ClientId = "terraform",
    [string]$ClientSecret = "terraform-local-secret",
    [string]$AdminUsername = "admin",
    [string]$AdminPassword = "admin"
)

$ErrorActionPreference = "Stop"

function Invoke-JsonRequest {
    param(
        [Parameter(Mandatory = $true)][ValidateSet("GET", "POST")] [string]$Method,
        [Parameter(Mandatory = $true)][string]$Uri,
        [hashtable]$Headers = @{},
        $Body = $null,
        [string]$ContentType = $null
    )

    $invokeParams = @{
        Method      = $Method
        Uri         = $Uri
        Headers     = $Headers
        ErrorAction = "Stop"
    }

    if ($null -ne $Body) {
        $invokeParams.Body = $Body
    }
    if ($ContentType) {
        $invokeParams.ContentType = $ContentType
    }

    Invoke-RestMethod @invokeParams
}

Write-Host "1. Getting admin token..."
$token = Invoke-JsonRequest -Method POST -Uri "$KeycloakUrl/realms/$Realm/protocol/openid-connect/token" -Body @{
    grant_type    = "password"
    client_id     = $ClientId
    client_secret = $ClientSecret
    username      = $AdminUsername
    password      = $AdminPassword
} -ContentType "application/x-www-form-urlencoded"

$headers = @{
    Authorization = "Bearer $($token.access_token)"
}

Write-Host "2. Looking up terraform client..."
$clients = Invoke-JsonRequest -Method GET -Uri "$KeycloakUrl/admin/realms/$Realm/clients?clientId=$ClientId" -Headers $headers
if (-not $clients -or $clients.Count -lt 1) {
    throw "terraform client was not found. Check that Keycloak imported the master realm."
}

$terraformClient = $clients | Select-Object -First 1

Write-Host "3. Looking up service account user..."
$serviceAccountUser = Invoke-JsonRequest -Method GET -Uri "$KeycloakUrl/admin/realms/$Realm/clients/$($terraformClient.id)/service-account-user" -Headers $headers

Write-Host "4. Looking up realm-management client..."
$realmManagementClients = Invoke-JsonRequest -Method GET -Uri "$KeycloakUrl/admin/realms/$Realm/clients?clientId=realm-management" -Headers $headers
if (-not $realmManagementClients -or $realmManagementClients.Count -lt 1) {
    throw "realm-management client was not found."
}

$realmManagementClient = $realmManagementClients | Select-Object -First 1

Write-Host "5. Looking up realm-admin role..."
$realmAdminRole = Invoke-JsonRequest -Method GET -Uri "$KeycloakUrl/admin/realms/$Realm/clients/$($realmManagementClient.id)/roles/realm-admin" -Headers $headers

Write-Host "6. Checking existing assignments..."
$existingRoles = @()
try {
    $existingRoles = Invoke-JsonRequest -Method GET -Uri "$KeycloakUrl/admin/realms/$Realm/users/$($serviceAccountUser.id)/role-mappings/clients/$($realmManagementClient.id)" -Headers $headers
} catch {
    $existingRoles = @()
}

if ($existingRoles | Where-Object { $_.id -eq $realmAdminRole.id }) {
    Write-Host "realm-admin is already assigned."
    exit 0
}

Write-Host "7. Assigning realm-admin to the service account..."
$payload = @(
    @{
        id   = $realmAdminRole.id
        name = $realmAdminRole.name
    }
) | ConvertTo-Json

Invoke-JsonRequest -Method POST -Uri "$KeycloakUrl/admin/realms/$Realm/users/$($serviceAccountUser.id)/role-mappings/clients/$($realmManagementClient.id)" -Headers $headers -Body $payload -ContentType "application/json" | Out-Null

Write-Host "Done. realm-admin was assigned to the terraform client service account."
