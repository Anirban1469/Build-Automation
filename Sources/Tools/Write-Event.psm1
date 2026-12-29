$ModulePath					=		[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module				-Name	"$($ModulePath)/Get-ConsoleColor.psm1"
Import-Module				-Name	"$($ModulePath)/Get-ScriptIdentifier.psm1"

Function IsNumber
{
	<#
	.Description
	Checks whether a given piece of text is a number. Empty strings are allowed.

	.Example
	# Write copyright information to the standard output.
	$IsNumber	=	IsNumber	-Text	"1994"

	.Synopsis
	Checks whether a given piece of text is a number.
	#>
	Param
	(
		[AllowEmptyString()]
		[Parameter(Mandatory = $True)]
		[System.String]
		$Text
	)

	$Number	=	[System.Management.Automation.PSReference] $Null

	If ([System.Double]::TryParse($Text, $Number))
	{
		If ([System.Double]::IsNaN($Number.Value) -Or [System.Double]::IsInfinity($Number.Value))
		{
			Return 	$False
		}

		Return 	$True
	}

	Return 	$False
}

Function Write-Event
{
	<#
	.Description
	Writes event details to the standard output, including the script identifier, as colored output.

	.Example
	# Write copyright information to the standard output.
	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	"Setup"																									`
				-Text		@("§Project§ will be setup using §Toolchain§.")

	.Synopsis
	Writes event details to the standard output.
	#>
	Param
	(
		# ScriptName length ranges from a minimum of 1 character to the standard value of maximum UNIX path length, PATH_MAX.
		[Parameter(Mandatory = $False)]
		[ValidateRange(1, 4096)]
		[System.Int32]
		$AllowedLength	=	5,

		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Append,

		[Parameter(Mandatory = $True)]
		[ValidateSet("Error", "Information", "Input", "Success", "Warning", IgnoreCase = $False)]
		[System.String]
		$Event,

		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$HighlightTextWithEventColor,

		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Identify,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName,

		[Parameter(Mandatory = $True)]
		[System.String[]]
		$Text
	)

	$EventColor					= 		Get-ConsoleColor		-Cached																`
																-Emphasize	$Event
	$HighlightColor				=		Get-ConsoleColor		-Cached																`
																-Emphasize	"Highlight"
	$NumberColor				=		Get-ConsoleColor		-Cached																`
																-Emphasize	"Number"
	$TextColor					=		Get-ConsoleColor		-Cached																`
																-Emphasize	"Text"

	$DecimalSeparator			=		[System.Globalization.CultureInfo]::CurrentCulture.NumberFormat.NumberDecimalSeparator
	$ForegroundColor			= 		$(If ($HighlightTextWithEventColor) { $EventColor } Else { $TextColor })
	$Pattern					=		"(\s+|§[^§]*§|[\w\$($DecimalSeparator)]+\b|\W)"
	$RegexOptions				= 		[System.Text.RegularExpressions.RegexOptions]::CultureInvariant
	$ScriptDelimeter			=		Get-ScriptIdentifier	-AllowedLength	$AllowedLength										`
																-Delimeter															`
																-ScriptName		$ScriptName
	$ScriptIdentifier			=		Get-ScriptIdentifier	-AllowedLength	$AllowedLength										`
																-ScriptName		$ScriptName
	
	For ($Index	= 0; $Index -Lt $Text.Length; $Index ++)
	{
		$Words					= 		[System.Text.RegularExpressions.Regex]::Split($Text[$Index], $Pattern, $RegexOptions)

		If ($Append -Or ($Index -Gt 0))
		{
			Write-Host	-NoNewline																									`
						-Object				$(" " * ($AllowedLength + 3))
		}
		Else
		{
			Write-Host	-ForegroundColor	$EventColor																				`
						-NoNewline																									`
						-Object				"$(If ($Identify) { $ScriptIdentifier } Else { $ScriptDelimeter }) "
		}

		ForEach ($Word In $Words)
		{
			If ([System.Environment]::NewLine -Eq $Word)
			{
				Write-Host	-NoNewLine																								`
							-Object		$(" " * 8)

				Continue
			}

			If ($Word.EndsWith("§") -And $Word.StartsWith("§"))
			{
				If (-Not ($Word.EndsWith("§§") -And $Word.StartsWith("§§")))
				{
					$InnerWord	=		$Word.Replace("§", [System.String]::Empty)
					$IsNumber	=		IsNumber	-Text	$InnerWord

					Write-Host	-ForegroundColor	$(If ($IsNumber) { $NumberColor } Else { $HighlightColor })						`
								-NoNewline																							`
								-Object				$InnerWord

					Continue
				}
			}

			$InnerWord			=		$Word.Replace("§§", "§")
			$IsNumber			=		IsNumber	-Text	$InnerWord

			Write-Host	-ForegroundColor	$(If ($IsNumber) { $NumberColor } Else { $ForegroundColor })							`
						-NoNewline																									`
						-Object				$InnerWord
		}

		If (($Event -Ne "Input") -Or ($Index -Ne ($Text.Length - 1)))
		{
			Write-Host
		}
	}
}

Export-ModuleMember	-Function	@("Write-Event")