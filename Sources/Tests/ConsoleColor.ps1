$ScriptName		=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition)
$ScriptPath		=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name	"$($ScriptPath)/../Tools/Get-ConsoleColor.psm1"
Import-Module	-Name	"$($ScriptPath)/../Tools/Write-Copyright.psm1"

$DefaultWindowsConsoleColors	=
@{
	"$([System.ConsoleColor]::Black)"		=	"#000000";
	"$([System.ConsoleColor]::Blue)"		=	"#0000FF";
	"$([System.ConsoleColor]::Cyan)"		=	"#00FFFF";
	"$([System.ConsoleColor]::DarkBlue)"	=	"#000080";
	"$([System.ConsoleColor]::DarkCyan)"	=	"#008080";
	"$([System.ConsoleColor]::DarkGray)"	=	"#808080";
	"$([System.ConsoleColor]::DarkGreen)"	=	"#008000";
	"$([System.ConsoleColor]::DarkMagenta)"	=	"#800080";
	"$([System.ConsoleColor]::DarkRed)"		=	"#800000";
	"$([System.ConsoleColor]::DarkYellow)"	=	"#808000";
	"$([System.ConsoleColor]::Gray)"		=	"#C0C0C0";
	"$([System.ConsoleColor]::Green)"		=	"#00FF00";
	"$([System.ConsoleColor]::Magenta)"		=	"#FF00FF";
	"$([System.ConsoleColor]::Red)"			=	"#FF0000";
	"$([System.ConsoleColor]::White)"		=	"#FFFFFF";
	"$([System.ConsoleColor]::Yellow)"		=	"#FFFF00";
}

Function Write-NearestConsoleColorRGBFromKnownColor
{
	Param
	(
		[System.Collections.Hashtable]
		$ColorPalette
	)

	$ColorPaletteType		=	"System.Collections.Generic.Dictionary[System.ConsoleColor, System.Drawing.Color]"
	$ConsoleColorPalette	=	New-Object	-TypeName	$ColorPaletteType

	ForEach ($ConsoleColor In [System.ConsoleColor].GetEnumValues())
	{
		$Hex					=	$ColorPalette[$ConsoleColor.ToString()]

		$ConsoleColorPalette.Add($ConsoleColor, [System.Drawing.ColorTranslator]::FromHtml($Hex))
	}

	ForEach ($KnownColor In [System.Drawing.KnownColor].GetEnumValues())
	{
		$Color					=					[System.Drawing.Color]::FromKnownColor($KnownColor)
		$NearestConsoleColor	=					Get-NearestConsoleColor	-Color					$Color							`
																			-ConsoleColorPalette	$ConsoleColorPalette

		Write-Host				-NoNewline																							`
								-Object				"$($KnownColor.ToString().PadRight(32))("
					
		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Red)"													`
								-NoNewline																							`
								-Object				"R"

		Write-Host				-NoNewline																							`
								-Object				": $($Color.R.ToString().PadLeft(3)), "
								
		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Green)"												`
								-NoNewline																							`
								-Object				"G"

		Write-Host				-NoNewline																							`
								-Object				": $($Color.G.ToString().PadLeft(3)), "
					
		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Blue)"												`
								-NoNewline																							`
								-Object				"B"
								
		Write-Host				-NoNewline																							`
								-Object				": $($Color.B.ToString().PadLeft(3))"
					
		Write-Host				-NoNewline																							`
								-Object				") -> "

		$NearestColor			=					$ConsoleColorPalette[$NearestConsoleColor]
					
		Write-Host				-ForegroundColor	"$($NearestConsoleColor)"														`
								-NoNewline																							`
								-Object				"$($NearestConsoleColor.ToString().PadRight(16))("

		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Red)"													`
								-NoNewline																							`
								-Object				"R"
					
		Write-Host				-ForegroundColor	"$($NearestConsoleColor)"														`
								-NoNewline																							`
								-Object				": $($NearestColor.R.ToString().PadLeft(3)), "

		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Green)"												`
								-NoNewline																							`
								-Object				"G"
								
		Write-Host				-ForegroundColor	"$($NearestConsoleColor)"														`
								-NoNewline																							`
								-Object				": $($NearestColor.G.ToString().PadLeft(3)), "

		Write-Host				-ForegroundColor	"$([System.ConsoleColor]::Blue)"												`
								-NoNewline																							`
								-Object				"B"
					
		Write-Host				-ForegroundColor	"$($NearestConsoleColor)"														`
								-NoNewline																							`
								-Object				": $($NearestColor.B.ToString().PadLeft(3))"

		Write-Host				-ForegroundColor	"$($NearestConsoleColor)"														`
								-Object				")"
	}
}

<#Write-Copyright								-Author			"Anirban Sarkar"														`
											-Date			$([System.DateTime]::Today)												`
											-ScriptName		$ScriptName
											-Term			$([System.TimeSpan]::Zero)#>
Write-NearestConsoleColorRGBFromKnownColor	-ColorPalette	$DefaultWindowsConsoleColors