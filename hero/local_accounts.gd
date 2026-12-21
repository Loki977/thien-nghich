extends RefCounted

# Offline profiles only. The bundled demo has access to the original three files.
const DEMO="test"
const ITERATIONS=120000
const HASH=HashingContext.HASH_SHA256

func file_for(id):
	return "user://account_"+id.sha256_text()+".json"

func save_for(id,index):
	var prefix="canh_sac" if id==DEMO else "player_"+id.sha256_text()
	return "user://%s_0%d.json"%[prefix,index+1]

# PBKDF2-HMAC-SHA256, one 32-byte block. Run off the rendering thread.
static func derive(secret,salt,rounds):
	var crypto=Crypto.new()
	var key=secret.to_utf8_buffer()
	var block=crypto.hmac_digest(HASH,key,salt+PackedByteArray([0,0,0,1]))
	var result=block.duplicate()
	for i in range(1,rounds):
		block=crypto.hmac_digest(HASH,key,block)
		for offset in [0,8,16,24]:
			result.encode_s64(offset,result.decode_s64(offset)^block.decode_s64(offset))
	return result

func authenticate(id,secret,creating):
	const INVALID="Sai tài khoản hoặc mật khẩu."
	const TAKEN="Tên tài khoản đã được sử dụng."
	if id==DEMO:
		if creating:return TAKEN
		return "" if secret=="123" else INVALID
	var path=file_for(id)
	var crypto=Crypto.new()
	if creating:
		if FileAccess.file_exists(path):return TAKEN
		var salt=crypto.generate_random_bytes(16)
		var digest=derive(secret,salt,ITERATIONS)
		var f=FileAccess.open(path,FileAccess.WRITE)
		if not f:return "Không tạo được tài khoản trên máy này."
		f.store_string(JSON.stringify({"salt":salt.hex_encode(),"digest":digest.hex_encode()}))
		f.flush()
		var err=f.get_error()
		f.close()
		return "" if err==OK else "Không lưu được tài khoản."
	if not FileAccess.file_exists(path):return INVALID
	var record=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not record is Dictionary:return INVALID
	var salt=str(record.get("salt","")).hex_decode()
	var expected=str(record.get("digest","")).hex_decode()
	if salt.size()!=16 or expected.size()!=32:return INVALID
	return "" if crypto.constant_time_compare(derive(secret,salt,ITERATIONS),expected) else INVALID

# Windows binds the encrypted login to the current OS user. Only the fixed
# command travels on the command line. Credentials travel through stdin.
static func protect(value:String,unlock:bool)->String:
	if OS.get_name()!="Windows" or value.is_empty():return ""
	var method="Unprotect" if unlock else "Protect"
	var command="""$ErrorActionPreference='Stop'
	try {
		Add-Type -AssemblyName System.Security
		$inputBytes=[Convert]::FromBase64String([Console]::ReadLine())
		$result=[Security.Cryptography.ProtectedData]::%s($inputBytes,$null,'CurrentUser')
		[Console]::WriteLine([Convert]::ToBase64String($result))
	} catch { [Console]::WriteLine('') }"""%method
	var exe=OS.get_environment("SystemRoot").path_join("System32/WindowsPowerShell/v1.0/powershell.exe")
	var process=OS.execute_with_pipe(exe,["-NoProfile","-NonInteractive","-WindowStyle","Hidden","-Command",command])
	if not process.has("stdio"):return ""
	var pipe:FileAccess=process.stdio
	pipe.store_line(value)
	pipe.flush()
	var line=pipe.get_line()
	pipe.close()
	return line

func remember_login(path,id,secret):
	var encrypted=protect(Marshalls.utf8_to_base64(JSON.stringify([id,secret])),false)
	if encrypted.is_empty():return false
	var file=FileAccess.open(path,FileAccess.WRITE)
	if not file:return false
	file.store_string(encrypted)
	file.flush()
	var ok=file.get_error()==OK
	file.close()
	return ok

func resume_login(path):
	var encoded=protect(FileAccess.get_file_as_string(path),true)
	if not encoded:return ""
	var pair=JSON.parse_string(Marshalls.base64_to_utf8(encoded))
	if not pair is Array or pair.size()!=2 or not pair[0] is String or not pair[1] is String:return ""
	return pair[0] if authenticate(pair[0],pair[1],false)=="" else ""
