$ModulePath					=			[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module				-Name		"$($ModulePath)/../Tools/Convert-TimeSpan.psm1"
Import-Module				-Name		"$($ModulePath)/../Tools/Test-ProjectPath.psm1"
Import-Module				-Name		"$($ModulePath)/../Tools/Write-Event.psm1"
Set-StrictMode				-Version	Latest

Function Remove-ProjectDirectory
{
	Param
	(
		[Parameter(Mandatory = $False)]
		[System.String]
		$Description,

		[Parameter(Mandatory = $True)]
		[System.String]
		$Path,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ProjectName,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName,

		[Parameter(Mandatory = $True)]
		[System.Boolean]
		$VerboseOutput
	)

	If ([System.String]::IsNullOrWhiteSpace($Description))
	{
		$Description		=	"directory"
	}

	$ErrorMessage			=	"The $($ProjectName) $($Description) path $($Path) does not exist."
	$InputPrompt			=	"Type in the $($Description) path:"

	Test-ProjectPath	-ErrorMessage	$ErrorMessage																				`
						-InputPrompt	$InputPrompt																				`
						-Path			$([ref]$Path)																				`
						-PathExists		$True																						`
						-PathType		$([Microsoft.PowerShell.Commands.TestPathType]::Container)									`
						-ScriptName		$ScriptName

	$Builder				=	New-Object	-TypeName	"$([System.Text.StringBuilder])"
	$Directories			=	[System.IO.Directory]::GetDirectories($Path, "*", [System.IO.SearchOption]::AllDirectories)
	$Files					=	[System.IO.Directory]::GetFiles($Path, "*", [System.IO.SearchOption]::AllDirectories)
	$RemovedDirectoryCount	=	0
	$RemovedFileCount		=	0

	[System.Array]::Sort($Directories)
	[System.Array]::Sort($Files)

	[System.Array]::Reverse($Directories)
	[System.Array]::Reverse($Files)

	If (($Directories.Length + $Files.Length)	-Eq	0)
	{
		$Builder.Append("No files or sub-directories exist inside §$($Description)§.")									|	Out-Null

		Write-Event	-Event		"Warning"																							`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@($Builder.ToString())

		Write-Host

		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@("Could not erase the §$($Description)§$(If ($Description -Ne "directory") { " directory" }).")
		Return
	}

	$TimeSpan				=	Measure-Command	-Expression																			`
	{
		ForEach ($FilePath In $Files)
		{
			$AbsolutePath	=	[System.IO.Path]::GetFullPath($FilePath)

			Try
			{
				[System.IO.File]::Delete($AbsolutePath)

				If ($VerboseOutput)
				{
					Write-Event	-Event		"Information"																			`
								-ScriptName	$ScriptName																				`
								-Text		@("Deleted the file §$($AbsolutePath)§.")
				}

				$RemovedFileCount	+= 1
			}
			Catch
			{
				$Builder.Append("Could not delete the file §$($AbsolutePath)§")											|	Out-Null

				If ($VerboseOutput)
				{
					$Builder.Append("because of the error: §$($_.Message)§")											|	Out-Null
				}

				$Builder.Append(".")																					|	Out-Null

				Write-Event	-Event		"Warning"																					`
							-ScriptName	$ScriptName																					`
							-Text		@($Builder.ToString())

				$Builder.Clear()
			}
		}

		ForEach ($DirectoryPath In $Directories)
		{
			$AbsolutePath	=	[System.IO.Path]::GetFullPath($DirectoryPath)

			Try
			{
				[System.IO.Directory]::Delete($AbsolutePath, $True)

				If ($VerboseOutput)
				{
					Write-Event	-Event		"Information"																			`
								-ScriptName	$ScriptName																				`
								-Text		@("Deleted the sub-directory §$($AbsolutePath)§.")
				}

				$RemovedDirectoryCount += 1
			}
			Catch
			{
				$Builder.Append("Could not delete the sub-directory §$($AbsolutePath)§")								|	Out-Null

				If ($VerboseOutput)
				{
					$Builder.Append("because of the error: §$($_.Message)§")											|	Out-Null
				}

				$Builder.Append(".")																					|	Out-Null

				Write-Event	-Event		"Warning"																					`
							-ScriptName	$ScriptName																					`
							-Text		@($Builder.ToString())

				$Builder.Clear()
			}
		}
	}

	If (($RemovedDirectoryCount -Eq $Directories.Length) -And ($RemovedFileCount -Eq $Files.Length))
	{
		If ($VerboseOutput)
		{
			Write-Host
		}

		$Builder.Append("Erased the §$($Description)§")																	|	Out-Null
		$Builder.Append("$(If ($Description -Ne "directory") { " directory" })")										|	Out-Null
		$Builder.Append(" containing ")																					|	Out-Null

		If ($Files.Length -Gt 0)
		{
			$Builder.Append("$($Files.Length) file$(If ($Files.Length -Ne 1) { "s" })")									|	Out-Null

			If ($Directories.Length -Gt 0)
			{
				$Builder.Append(" and ")																				|	Out-Null
			}
		}

		If ($Directories.Length -Gt 0)
		{
			$Builder.Append("$($Directories.Length) sub-director")														|	Out-Null

			If ($Directories.Length -Ne 1)
			{
				$Builder.Append("ies")																					|	Out-Null
			}
			Else
			{
				$Builder.Append("y")																					|	Out-Null
			}
		}

		$Builder.Append(" in ")																							|	Out-Null
		$Builder.Append($(Convert-TimeSpan	-Date:		$False																		`
											-Time:		$True																		`
											-TimeSpan	$TimeSpan))														|	Out-Null
		$Builder.Append(".")																							|	Out-Null

		Write-Event	-Event		"Success"																							`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@($Builder.ToString())
	}
	Else
	{
		$Builder.Append("Could not delete ")																			|	Out-Null

		If (($RemovedDirectoryCount + $RemovedFileCount) -Gt 0)
		{
			If ($RemovedFileCount -Lt $Files.Length)
			{
				$Builder.Append("$($Files.Length - $RemovedFileCount) of ")												|	Out-Null
			}

			If ($Files.Length -Gt 0)
			{
				$Builder.Append("$($Files.Length) file$(If ($Files.Length -Ne 1) { "s" })")								|	Out-Null
			}

			If ($RemovedDirectoryCount -Lt $Directories.Length)
			{
				If ($RemovedFileCount -Lt $Files.Length)
				{
					$Builder.Append(" and ")																			|	Out-Null
				}

				$Builder.Append("$($Directories.Length - $RemovedDirectoryCount) of ")									|	Out-Null
			}

			If ($Directories.Length -Gt 0)
			{
				$Builder.Append("$($Directories.Length) sub-director")													|	Out-Null

				If ($Directories.Length -Ne 1)
				{
					$Builder.Append("ies")																				|	Out-Null
				}
				Else
				{
					$Builder.Append("y")																				|	Out-Null
				}
			}
		}
		Else
		{
			If ($Files.Length -Gt 0)
			{
				$Builder.Append("$($Files.Length) file$(If ($Files.Length -Ne 1) { "s" })")								|	Out-Null
			}

			If ($Directories.Length -Gt 0)
			{
				$Builder.Append("$($Directories.Length) sub-director")													|	Out-Null

				If ($Directories.Length -Ne 1)
				{
					$Builder.Append("ies")																				|	Out-Null
				}
				Else
				{
					$Builder.Append("y")																				|	Out-Null
				}
			}
		}

		$Builder.Append(" within the $($Description) directory.")														|	Out-Null

		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@($Builder.ToString())

		$Builder.Clear()
		$Builder.Append("Could not erase the §$($Description)§$(If ($Description -Ne "directory") { " directory" })")|	Out-Null

		If ($VerboseOutput)
		{
			$Builder.Append(" and expended ")																			|	Out-Null
			$Builder.Append($(Convert-TimeSpan	-Date		$False																	`
												-Time 		$True																	`
												-TimeSpan	$TimeSpan))													|	Out-Null
		}

		$Builder.Append(".")																							|	Out-Null

		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@($Builder.ToString())
	}
}

Export-ModuleMember	-Function	@("Remove-ProjectDirectory")