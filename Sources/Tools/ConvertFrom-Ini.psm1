Set-StrictMode		-Version	Latest

Function ConvertFrom-Ini
{
	<#
	.Description
	Converts an INI file into a HashTable of sections.

	.Example
	# Convert an INI file into a HashTable.
	ConvertFrom-Ini	-Path	$Path

	.Synopsis
	Converts an INI file into a HashTable.
	#>
	[OutputType([System.Collections.Hashtable])]
	Param
	(
		[Parameter(Mandatory = $True, ValueFromPipeline = $True)]
		[System.String]
		$Path
	)

	Process
	{
		$Section	=		[System.String]::Empty
		
		If ([System.IO.File]::Exists($Path))
		{
			$INI	=		@{ "$($Section)" = @{}; }

			Switch	-File	$Path																									`
					-Regex
			{
				"^\[(.+)\]$"
				{
					$Section	=	$Matches[1].Trim()

					If (-Not $INI.ContainsKey($Section))
					{
						$INI[$Section] = @{}
					}
				}

				"^\s*([^#].+?)\s*=\s*(.*)"
				{
					$Key		=	$Matches[1].Trim()
					$Value		=	$Matches[2].Trim()

					If ($Key.StartsWith("#") -Or $Key.StartsWith(";"))
					{
						Continue
					}

					$INI[$Section][$Key] = $Value
				}
			}

			Return 	$INI
		}

		Return 		$Null
	}
}

Export-ModuleMember		-Function	@("ConvertFrom-Ini")