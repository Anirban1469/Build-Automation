# Module manifest for module "ConvertFrom-Ini"
@{
	Author					=	"Anirban Sarkar"
	CLRVersion				=	"4.0.30319.1"
	CompanyName				=	[System.String]::Empty
	Copyright				=	"Copyright © 2026 - $([System.DateTime]::Today.Year) Anirban Sarkar, all rights reserved."
	Description				=	"Converts an INI file into a HashTable."
	DotNetFrameworkVersion	=	"4.0"
	FileList				=	@("ConvertFrom-Ini.psm1")
	FunctionsToExport		=	@("ConvertFrom-Ini")
	GUID					=	[System.Guid]::ParseExact("BAD20262-E15A-4DF9-9740-C7430CADCEC6", "D")
	ModuleVersion			=	"1.0"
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
	RootModule				=	"ConvertFrom-Ini.psm1"
}