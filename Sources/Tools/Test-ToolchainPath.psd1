# Module manifest for module "Test-ToolchainPath"
@{
	Author					=	"Anirban Sarkar"
	CLRVersion				=	"4.0.30319.1"
	CompanyName				=	[System.String]::Empty
	Copyright				=	"Copyright © 2026 - $([System.DateTime]::Today.Year) Anirban Sarkar, all rights reserved."
	Description				=	"Tests whether a path to a toolchain is valid."
	DotNetFrameworkVersion	=	"4.0"
	FileList				=	@("Test-ToolchainPath.psm1")
	FunctionsToExport		=	@("Test-ToolchainPath")
	GUID					=	[System.Guid]::ParseExact("BAD20268-0168-4783-A341-13DACEAA1E10", "D")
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
	RootModule				=	"Test-ToolchainPath.psm1"
}