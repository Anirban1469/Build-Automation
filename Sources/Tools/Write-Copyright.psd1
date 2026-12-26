# Module manifest for module "Write-Copyright"
@{
	Author					=	"Anirban Sarkar"
	CLRVersion				=	"4.0.30319.1"
	CompanyName				=	[System.String]::Empty
	Copyright				=	"Copyright © 2026 - $([System.DateTime]::Today.Year) Anirban Sarkar, all rights reserved."
	Description				=	"Writes copyright information to the standard output."
	DotNetFrameworkVersion	=	"4.0"
	FileList				=	@("Write-Copyright.psm1")
	FunctionsToExport		=	@("Write-Copyright")
	GUID					=	[System.Guid]::ParseExact("BAD20269-AF17-4B44-B19E-4C1BDC0F9A6E", "D")
	ModuleVersion			=	"2.1"
	PowerShellVersion		=	"2.0"
	PrivateData				=
	@{
		PSData	=
		@{
			IconUri						=	[System.String]::Empty
			LicenseUri					=	[System.String]::Empty
			ProjectUri					=	[System.String]::Empty
			PublishedDate				=	"2026-12-26"
			RequireLicenseAcceptance	=	$True
		}
	}
	RootModule				=	"Write-Copyright.psm1"
}