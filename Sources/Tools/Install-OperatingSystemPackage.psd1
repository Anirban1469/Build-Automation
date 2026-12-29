# Module manifest for module "Install-OperatingSystemPackage"
@{
	Author					=	"Anirban Sarkar"
	CLRVersion				=	"4.0.30319.1"
	CompanyName				=	[System.String]::Empty
	Copyright				=	"Copyright © 2026 - $([System.DateTime]::Today.Year) Anirban Sarkar, all rights reserved."
	Description				=	"Installs a package for the operating system using a package manager, if present."
	DotNetFrameworkVersion	=	"4.0"
	FileList				=	@("Install-OperatingSystemPackage.psm1")
	FunctionsToExport		=	@("Install-OperatingSystemPackage")
	GUID					=	[System.Guid]::ParseExact("BAD20266-D88F-4506-AAB3-203B99812A39", "D")
	ModuleVersion			=	"1.0"
	PowerShellVersion		=	"2.0"
	PrivateData				=
	@{
		PSData	=
		@{
			IconUri						=	[System.String]::Empty
			LicenseUri					=	[System.String]::Empty
			ProjectUri					=	[System.String]::Empty
			PublishedDate				=	"2026-12-28"
			RequireLicenseAcceptance	=	$True
		}
	}
	RootModule				=	"Install-OperatingSystemPackage.psm1"
}