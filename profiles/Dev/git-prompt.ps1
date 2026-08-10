function prompt (){
  $path = $(GET-Location).Path                                             # Get the current working directory path
  $path = $path.toLower() -replace '^([a-z]):', '/$1' -replace '\\', '/'   # Convert the path to lowercase and replace drive letter and backslashes with forward slashes
  Write-Host ""                                                            # Print a blank line before the prompt for spacing
  Write-Host "$path" -ForegroundColor Green                                # Print the path in green
  Write-Host "> " -NoNewline -ForegroundColor Green                        # Print the prompt symbol in green
}
