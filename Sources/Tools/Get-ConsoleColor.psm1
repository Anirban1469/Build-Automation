$Verbose				=			$VerbosePreference -Eq [System.Management.Automation.ActionPreference]::Continue

# Required for Windows PowerShell
[System.Reflection.Assembly]::LoadWithPartialName("System.Drawing")

Set-StrictMode			-Version	Latest

$ANSIColorIdentifiers	=
@{
	"$([System.ConsoleColor]::Black)"										=	"4;0";
	"$([System.ConsoleColor]::Blue)"										=	"4;12";
	"$([System.ConsoleColor]::Cyan)"										=	"4;14";
	"$([System.ConsoleColor]::DarkBlue)"									=	"4;4";
	"$([System.ConsoleColor]::DarkCyan)"									=	"4;6";
	"$([System.ConsoleColor]::DarkGray)"									=	"4;8";
	"$([System.ConsoleColor]::DarkGreen)"									=	"4;2";
	"$([System.ConsoleColor]::DarkMagenta)"									=	"4;5";
	"$([System.ConsoleColor]::DarkRed)"										=	"4;1";
	"$([System.ConsoleColor]::DarkYellow)"									=	"4;3";
	"$([System.ConsoleColor]::Gray)"										=	"4;7";
	"$([System.ConsoleColor]::Green)"										=	"4;10";
	"$([System.ConsoleColor]::Magenta)"										=	"4;13";
	"$([System.ConsoleColor]::Red)"											=	"4;9";
	"$([System.ConsoleColor]::White)"										=	"4;15";
	"$([System.ConsoleColor]::Yellow)"										=	"4;11";
}
$CachedBackgroundColor	=	$Null
$CachedForegroundColor	=	$Null
$ColorPaletteType		=	"$([System.Collections.Generic.Dictionary[System.ConsoleColor, System.Drawing.Color]])"
$Table					=
@{
	"$([System.ConsoleColor]::Black)|$([System.ConsoleColor]::Gray)"		=
	@{
		"Error"			=	[System.ConsoleColor]::Red;
		"Highlight"		=	[System.ConsoleColor]::White;
		"Information"	=	[System.ConsoleColor]::DarkBlue;
		"Input"			=	[System.ConsoleColor]::Magenta;
		"Number"		=	[System.ConsoleColor]::Cyan;
		"Success"		=	[System.ConsoleColor]::Green;
		"Text"			=	[System.ConsoleColor]::DarkGray;
		"Warning"		=	[System.ConsoleColor]::Yellow;
	};

	"$([System.ConsoleColor]::White)|$([System.ConsoleColor]::DarkGray)"	=
	@{
		"Error"			=	[System.ConsoleColor]::Red;
		"Highlight"		=	[System.ConsoleColor]::Black;
		"Information"	=	[System.ConsoleColor]::Blue;
		"Input"			=	[System.ConsoleColor]::Magenta;
		"Number"		=	[System.ConsoleColor]::Cyan;
		"Success"		=	[System.ConsoleColor]::Green;
		"Text"			=	[System.ConsoleColor]::Gray;
		"Warning"		=	[System.ConsoleColor]::Yellow;
	};

	"$([System.ConsoleColor]::Black)|$([System.ConsoleColor]::White)"		=
	@{
		"Error"			=	[System.ConsoleColor]::Red;
		"Highlight"		=	[System.ConsoleColor]::White;
		"Information"	=	[System.ConsoleColor]::DarkBlue;
		"Input"			=	[System.ConsoleColor]::Magenta;
		"Number"		=	[System.ConsoleColor]::Cyan;
		"Success"		=	[System.ConsoleColor]::Green;
		"Text"			=	[System.ConsoleColor]::DarkGray;
		"Warning"		=	[System.ConsoleColor]::Yellow;
	};
}

Function Get-ANSIColor
{
	<#
	.Description
	Gets red, green and blue color values from the terminal as a System.Drawing.Color for an ANSI color escape sequence.

	.Example
	# Get color from the terminal for the color ANSI escape sequence "4;0" or black.
	Get-ANSIColor	-Identifier	"4;0"

	.Synopsis
	Gets color information from the terminal for an ANSI color escape sequence.
	#>
	Param
	(
		[System.String]
		[Parameter(Mandatory = $True)]
		$Identifier,

		[System.String]
		[Parameter(Mandatory = $False)]
		$Sequence	=	"`e]{0};?`e\"
	)

	Write-Host	-Object	"$($Sequence	-F	@($Identifier))"

	$Sequence	=	[System.String]::Empty

	While ($True)
	{
		$Sequence	+=	[System.Console]::ReadKey($True).KeyChar

		If ($Sequence.EndsWith("`e\") -Or ($Sequence[$Sequence.Length - 1] -Eq "`a"))
		{
			Break
		}
	}

	[System.Console]::SetCursorPosition(0, [System.Console]::CursorTop - 1)

	If ($Sequence -Match "`e\]$($Identifier);rgb:([0-9A-Fa-f]+)/([0-9A-Fa-f]+)/([0-9A-Fa-f]+)")
	{
		$ARGB		=	"FF$($Matches[1].SubString(0, 2))$($Matches[2].SubString(0, 2))$($Matches[3].SubString(0, 2))"

		Return	[System.Drawing.Color]::FromArgb([System.Int32]::Parse($ARGB, [System.Globalization.NumberStyles]::HexNumber))
	}

	Return 	[System.Drawing.Color]::Empty
}

Function Get-ConsoleColor
{
	<#
	.Description
	Gets the computed console color for emphasized text based on the host’s foreground and background colors at the time of invocation.

	.Example
	# Get the console colors for emphasized text.
	$ErrorColor			=	Get-ConsoleColor	-Emphasize "Error"
	$HighlightColor		=	Get-ConsoleColor	-Emphasize "Highlight"
	$InformationColor	=	Get-ConsoleColor	-Emphasize "Information"
	$InputColor			=	Get-ConsoleColor	-Emphasize "Input"
	$NumberColor		=	Get-ConsoleColor	-Emphasize "Number"
	$SuccessColor		=	Get-ConsoleColor	-Emphasize "Success"
	$TextColor			=	Get-ConsoleColor	-Emphasize "Text"
	$WarningColor		=	Get-ConsoleColor	-Emphasize "Warning"

	.Synopsis
	Gets the console color for emphasized text.
	#>
	Param
	(
		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Cached	=	$False,

		[System.String]
		[ValidateSet("Error", "Highlight", "Information", "Input", "Number", "Success", "Text", "Warning", IgnoreCase =	$False)]
		$Emphasize
	)

	If ($Cached)
	{
		If (($Null -Ne $CachedBackgroundColor) -And ($Null -Ne $CachedForegroundColor))
		{
			Write-Verbose	-Message	"Using cached BackgroundColor and ForegroundColor."

			Return 	$Table["$($CachedBackgroundColor)|$($CachedForegroundColor)"][$Emphasize]
		}
	}

	$ANSIColorPalette		=	New-Object	-TypeName	$ColorPaletteType
	$BackgroundColor		=	[System.Console]::BackgroundColor
	$ForegroundColor		=	[System.Console]::ForegroundColor

	Switch ([System.Environment]::OSVersion.Platform)
	{
		"$([System.PlatformID]::Unix)"
		{
			If ($Host.UI.SupportsVirtualTerminal)
			{
				ForEach ($ConsoleColor In [System.ConsoleColor].GetEnumValues())
				{
					$ANSICode				=	$ANSIColorIdentifiers[$ConsoleColor.ToString()]
					$ANSIColor				=	Get-ANSIColor			-Identifier				$ANSICode

					$ANSIColorPalette.Add($ConsoleColor, $ANSIColor)
				}

				If (-Not [System.Enum]::IsDefined([System.ConsoleColor], $BackgroundColor))
				{
					If ($Verbose)
					{
						Write-Warning	-Message	"Using ANSI escape sequence to obtain the BackgroundColor of the terminal."
					}

					$ANSIBackgroundColor	=	Get-ANSIColor			-Identifier				"11"
					$BackgroundColor		=	Get-NearestConsoleColor	-Color					$ANSIBackgroundColor				`
																		-ConsoleColorPalette	$ANSIColorPalette
				}

				If (-Not [System.Enum]::IsDefined([System.ConsoleColor], $ForegroundColor))
				{
					If ($Verbose)
					{
						Write-Warning	-Message	"Using ANSI escape sequence to obtain the ForegroundColor of the terminal."
					}

					$ANSIForegroundColor	=	Get-ANSIColor			-Identifier				"10"
					$ForegroundColor		=	Get-NearestConsoleColor	-Color					$ANSIForegroundColor				`
																		-ConsoleColorPalette	$ANSIColorPalette
				}
			}
		}
	}

	$CachedBackgroundColor	=	$BackgroundColor
	$CachedForegroundColor	=	$ForegroundColor

	Return 	$Table["$($BackgroundColor)|$($ForegroundColor)"][$Emphasize]
}

Function Get-NearestConsoleColor
{
	<#
	.Description
	Gets the nearest ConsoleColor from a color palette, for a color, using Euclidean distance.

	.Synopsis
	Gets the nearest ConsoleColor from a color palette, for a color.
	#>
	Param
	(
		[System.Drawing.Color]
		$Color,

		[System.Collections.Generic.Dictionary[System.ConsoleColor, System.Drawing.Color]]
		$ConsoleColorPalette
	)

	$ColorVector			=	New-Object	-ArgumentList	@($Color.B, $Color.G, $Color.R)											`
											-TypeName		"$([System.Numerics.Vector3])"
	$MinimumDistance		=	[System.Single]::MaxValue
	$NearestConsoleColor	=	$Null

	ForEach ($ConsoleColor In $ConsoleColorPalette.GetEnumerator())
	{
		$ConsoleColorVector	=	New-Object	-ArgumentList	@($ConsoleColor.Value.B, $ConsoleColor.Value.G, $ConsoleColor.Value.R)	`
											-TypeName		"$([System.Numerics.Vector3])"
		$Distance			=	[System.Numerics.Vector3]::Distance($ColorVector, $ConsoleColorVector)

		If ($Distance -Lt $MinimumDistance)
		{
			$MinimumDistance		=	$Distance
			$NearestConsoleColor	=	$ConsoleColor.Key
		}
	}

	Return 	$NearestConsoleColor
}

Function Test-ConsoleColor
{
	<#
	.Description
	Retrieves a theme of colors from the color table based on the host’s foreground and background colors at the time of invocation.

	.Synopsis
	Tests the color theme by retrieving colors from the color table based on the host’s foreground and background colors.
	#>
	Param()

	$ANSIColorPalette	=	New-Object -TypeName $ColorPaletteType
	$BackgroundColor	=	[System.Console]::BackgroundColor
	$ForegroundColor	=	[System.Console]::ForegroundColor
	$Verbose			=	$VerbosePreference -Eq [System.Management.Automation.ActionPreference]::Continue

	Switch ([System.Environment]::OSVersion.Platform)
	{
		"$([System.PlatformID]::Unix)"
		{
			If ($Host.UI.SupportsVirtualTerminal)
			{
				ForEach ($ConsoleColor In [System.ConsoleColor].GetEnumValues())
				{
					$ANSIColor				=	Get-ANSIColor			-Identifier				$ANSIColorIdentifiers[$ConsoleColor]

					$ANSIColorPalette.Add($ConsoleColor, $ANSIColor)
				}

				If (-Not [System.Enum]::IsDefined([System.ConsoleColor], $BackgroundColor))
				{
					If ($Verbose)
					{
						Write-Warning	-Message	"Using ANSI escape sequence to obtain the BackgroundColor of the terminal."
					}

					$ANSIBackgroundColor	=	Get-ANSIColor			-Identifier				"11"
					$BackgroundColor		=	Get-NearestConsoleColor	-Color					$ANSIBackgroundColor				`
																		-ConsoleColorPalette	$ANSIColorPalette
				}

				If (-Not [System.Enum]::IsDefined([System.ConsoleColor], $ForegroundColor))
				{
					If ($Verbose)
					{
						Write-Warning	-Message	"Using ANSI escape sequence to obtain the ForegroundColor of the terminal."
					}

					$ANSIForegroundColor	=	Get-ANSIColor			-Identifier				"10"
					$ForegroundColor		=	Get-NearestConsoleColor	-Color					$ANSIForegroundColor				`
																		-ConsoleColorPalette	$ANSIColorPalette
				}
			}
		}
	}

	ForEach ($Pair In $Table["$($BackgroundColor)|$($ForegroundColor)"].GetEnumerator())
	{
		Write-Host	-ForegroundColor	$Pair.Value																					`
					-Object				$Pair.Key
	}
}

Export-ModuleMember		-Function	@("Get-ConsoleColor", "Get-NearestConsoleColor", "Test-ConsoleColor")