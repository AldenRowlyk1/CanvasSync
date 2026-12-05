param([switch]$Setup)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$base='https://erau.instructure.com'
$state=Join-Path $env:LOCALAPPDATA 'ERAUCanvasSync'
$config=Join-Path $state 'config.json'; $secret=Join-Path $state 'token.txt'
New-Item -ItemType Directory -Force $state | Out-Null
$lock=[IO.File]::Open((Join-Path $state 'sync.lock'),'OpenOrCreate','ReadWrite','None')
try {
if($Setup){
 $school=(Read-Host 'Canvas HTTPS origin (blank for ERAU)').Trim().TrimEnd('/')
 if(!$school){$school=$base}
 $origin=[uri]$school
 if(!$origin.IsAbsoluteUri -or $origin.Scheme -ne 'https' -or $origin.Port -ne 443 -or $origin.UserInfo -or $origin.AbsolutePath -ne '/' -or $origin.Query -or $origin.Fragment){throw 'Enter an HTTPS Canvas origin only'}
 $root=(Read-Host 'Cloud storage root full path').Trim('"')
 if(!(Test-Path -LiteralPath $root -PathType Container)){throw 'Folder not found'}
 $newToken=Read-Host 'Canvas token (hidden)' -AsSecureString
 if($newToken.Length -eq 0){throw 'No token entered. Run setup again and copy the actual Canvas token after the prompt appears.'}
 $newCred=New-Object System.Management.Automation.PSCredential('Canvas',$newToken)
 try {Invoke-WebRequest -UseBasicParsing -Uri ($school+'/api/v1/users/self') -Headers @{Authorization=('Bearer '+$newCred.GetNetworkCredential().Password)} -MaximumRedirection 0 -TimeoutSec 60 | Out-Null}
 catch {throw 'Canvas authentication check failed. Verify the website, token expiration, and university permissions.'}
 $newToken | ConvertFrom-SecureString | Set-Content $secret
 Write-Host 'Canvas authentication successful'
 @{root=(Join-Path $root 'Canvas Course Materials');base=$school;configured=(Get-Date).ToString('o')} | ConvertTo-Json | Set-Content $config
}
$c=Get-Content $config -Raw | ConvertFrom-Json
if($c.base){$base=$c.base}
$canvasHost=([uri]$base).Host
$cred=New-Object System.Management.Automation.PSCredential('Canvas',(Get-Content $secret | ConvertTo-SecureString))
$headers=@{Authorization=('Bearer '+$cred.GetNetworkCredential().Password)}
$log=Join-Path $state 'sync.log'
function Log($s){Write-Host $s; Add-Content $log "$(Get-Date -Format s) $s"}
function Api([string]$url){
 if($url.StartsWith('/')){$url=$base+$url}
 while($url){
  $u=[uri]$url
  if($u.Scheme -ne 'https' -or $u.Host -ne $canvasHost -or $u.Port -ne 443 -or !$u.AbsolutePath.StartsWith('/api/v1/')){throw 'Unexpected API URL'}
  for($attempt=0;$attempt -lt 4;$attempt++){
   try{$r=Invoke-WebRequest -UseBasicParsing -Uri $u -Headers $headers -MaximumRedirection 0 -TimeoutSec 120;break}
   catch{$status=0;if($_.Exception.Response){$status=[int]$_.Exception.Response.StatusCode};if($attempt -eq 3 -or ($status -ne 0 -and $status -ne 429 -and $status -lt 500)){throw};Start-Sleep -Seconds ([math]::Pow(2,$attempt)*5)}
  }
  foreach($item in (ConvertFrom-Json $r.Content)){if($null -ne $item){$item}}
  $url=$null
  if(([string]$r.Headers['Link']) -match '<([^>]+)>\s*;\s*rel="next"'){$url=$Matches[1]}
 }
}
function TryApi($url,$label){try{Api $url}catch{Log "$label failed: $($_.Exception.GetType().Name)"}}
function Safe($s){$s=([string]$s -replace '[<>:"/\\|?*\x00-\x1f]','_').Trim(' ','.');if(!$s){$s='Unnamed'};$s}
function Folder($p){[IO.Directory]::CreateDirectory($p) | Out-Null}
function ShortPath($path){
 $parent=[IO.Path]::GetDirectoryName($path);$leaf=[IO.Path]::GetFileName($path)
 $limit=240-$parent.Length-1
 if($limit -lt 24){throw 'Parent folder path too long'}
 if($leaf.Length -le $limit){return $path}
 $ext=[IO.Path]::GetExtension($leaf);if($ext.Length -gt 12){$ext=''}
 $stem=[IO.Path]::GetFileNameWithoutExtension($leaf)
 $hash=[BitConverter]::ToString(([Security.Cryptography.SHA256]::Create()).ComputeHash([Text.Encoding]::UTF8.GetBytes($leaf))).Replace('-','').Substring(0,10)
 $n=$limit-$ext.Length-$hash.Length-1
 Join-Path $parent ($stem.Substring(0,[Math]::Min($n,$stem.Length))+'_'+$hash+$ext)
}
function SaveText($path,$value){try{$path=ShortPath $path;$value=[string]$value;if(!(Test-Path -LiteralPath $path) -or [IO.File]::ReadAllText($path) -ne $value){[IO.File]::WriteAllText($path,$value,[Text.Encoding]::UTF8)}}catch{Log "Text save failed: $($_.Exception.GetType().Name)"}}
function Plain($html){$s=[string]$html;$s=$s -replace '(?is)<(script|style)\b[^>]*>.*?</\1>','' -replace '(?i)<(?:br\s*/?|/p|/div|/li|/h[1-6]|/tr)>',[Environment]::NewLine -replace '<[^>]+>','';[Net.WebUtility]::HtmlDecode($s)}
function Download($f){
 if(!$f.id -or !$f.url -or $f.locked_for_user -or $f.hidden_for_user){return}
 if($seen.ContainsKey([string]$f.id)){return}
 $tmp=Join-Path $state ([guid]::NewGuid().ToString()+'.tmp')
 try{
 $dest=ShortPath (Join-Path $attachments ("$($f.id)_"+(Safe $f.display_name)))
 $stamp=Join-Path $state ("v2_${cid}_$($f.id).txt")
 if((Test-Path -LiteralPath $dest) -and (Test-Path $stamp) -and ((Get-Content $stamp -Raw).Trim() -eq [string]$f.updated_at)){$seen[[string]$f.id]=$true;return}
 $u=[uri]$f.url;if($u.Scheme -ne 'https'){throw 'Non HTTPS download'}
 Invoke-WebRequest -UseBasicParsing -Uri $u -OutFile $tmp -TimeoutSec 180
 if($null -ne $f.size -and (Get-Item $tmp).Length -ne [long]$f.size){throw 'Size mismatch'}
 Move-Item -LiteralPath $tmp -Destination $dest -Force
 [string]$f.updated_at | Set-Content $stamp
 $seen[[string]$f.id]=$true
 Log "Downloaded $($f.id) $($f.display_name)"
 }catch{Log "File $($f.id) download failed: $($_.Exception.GetType().Name)"}finally{Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}
}
function FileId($id){if(!$id -or $seen.ContainsKey([string]$id)){return};$f=TryApi "/api/v1/courses/$cid/files/$id" "File $id metadata";if($f){Download $f}}
function SaveContent($folder,$id,$title,$html,$link){
 $decoded=[Net.WebUtility]::HtmlDecode([string]$html)
 $links=@([regex]::Matches($decoded,'(?i)(?:href|src)\s*=\s*["'']([^"'']+)["'']') | ForEach-Object {$_.Groups[1].Value})
 $safeLinks=@($links | ForEach-Object { ($_ -split '[?#]')[0] } | Where-Object {$_ -match '^https?://|^/'} | Select-Object -Unique)
 $nl=[Environment]::NewLine
 SaveText (Join-Path $folder ("${id}_"+(Safe $title)+'.txt')) (@($title,($link -split '[?#]')[0],'',(Plain $html),'','Links:',($safeLinks -join $nl)) -join $nl)
 foreach($m in [regex]::Matches($decoded,'(?i)/(?:api/v1/)?courses/(\d+)/files/(\d+)')){if($m.Groups[1].Value -eq [string]$cid){FileId $m.Groups[2].Value}}
}
Folder $c.root
$courses=@(Api '/api/v1/courses?enrollment_state=active&per_page=100')
foreach($course in $courses){
 if(!$course.name){continue};$cid=$course.id;$seen=@{}
 try {
 $dir=Join-Path $c.root ((Safe ([string]$course.name).Substring(0,[Math]::Min(65,([string]$course.name).Length)))+' ['+$cid+']');Folder $dir
 $attachments=Join-Path $dir 'Attachments';$assign=Join-Path $dir 'Assignments';$pages=Join-Path $dir 'Pages';$mods=Join-Path $dir 'Modules';$ann=Join-Path $dir 'Announcements'
 foreach($p in @($attachments,$assign,$pages,$mods,$ann)){Folder $p}
 Log "COURSE $cid $($course.name)"
 foreach($f in @(TryApi "/api/v1/courses/$cid/files?per_page=100" 'Files')){Download $f}
 foreach($a in @(TryApi "/api/v1/courses/$cid/assignments?per_page=100" 'Assignments')){if(!$a.locked_for_user){SaveContent $assign $a.id $a.name $a.description $a.html_url}}
 $pageKeys=@{}
 function ReadPage($slug){if(!$slug -or $pageKeys.ContainsKey([string]$slug)){return};$pageKeys[[string]$slug]=$true;$encoded=[uri]::EscapeDataString([string]$slug);$p=TryApi "/api/v1/courses/$cid/pages/$encoded" 'Page detail';if($p -and !$p.locked_for_user){SaveContent $pages $p.page_id $p.title $p.body $p.html_url}}
 foreach($p in @(TryApi "/api/v1/courses/$cid/pages?per_page=100" 'Pages')){ReadPage $p.url}
 foreach($m in @(TryApi "/api/v1/courses/$cid/modules?per_page=100" 'Modules')){
  if($m.state -eq 'locked'){continue};$lines=@($m.name)
  foreach($i in @(TryApi "/api/v1/courses/$cid/modules/$($m.id)/items?per_page=100" 'Module items')){
   $lines+= "$($i.type): $($i.title) $(([string]$i.html_url -split '[?#]')[0]) $(([string]$i.external_url -split '[?#]')[0])"
   if($i.type -eq 'File'){FileId $i.content_id};if($i.type -eq 'Page'){ReadPage $i.page_url}
  };SaveText (Join-Path $mods ("$($m.id)_"+(Safe $m.name)+'.txt')) ($lines -join [Environment]::NewLine)
 }
 $detail=TryApi "/api/v1/courses/${cid}?include[]=syllabus_body" 'Syllabus';if($detail.syllabus_body){SaveContent $dir 'syllabus' 'Syllabus' $detail.syllabus_body "$base/courses/$cid/assignments/syllabus"}
 foreach($a in @(TryApi "/api/v1/announcements?context_codes[]=course_$cid&per_page=100" 'Announcements')){SaveContent $ann $a.id $a.title $a.message $a.html_url}
 Log "Course $cid local files: $(@(Get-ChildItem -LiteralPath $dir -Recurse -File).Count)"
 } catch { Log "Course $cid processing failed: $($_.Exception.GetType().Name)" }
}
Log 'Sync pass finished'
if((Get-Date) -gt ([datetime]$c.configured).AddDays(25)){Write-Warning 'Canvas token may expire soon; use -Setup to renew.'}
} finally {$lock.Dispose()}
