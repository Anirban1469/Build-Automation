# Module manifest for module "Write-Event"
@{
	Author					=	"Anirban Sarkar"
	CLRVersion				=	"4.0.30319.1"
	CompanyName				=	[System.String]::Empty
	Copyright				=	"Copyright © 2026 - $([System.DateTime]::Today.Year) Anirban Sarkar, all rights reserved."
	Description				=	"Writes event details to the standard output."
	DotNetFrameworkVersion	=	"4.0"
	FileList				=	@("Write-Event.psm1")
	FunctionsToExport		=	@("Write-Event")
	GUID					=	[System.Guid]::ParseExact("BAD2026A-ECEC-48C5-AB55-9474247B5748", "D")
	ModuleVersion			=	"1.1"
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
	RootModule				=	"Write-Event.psm1"
}