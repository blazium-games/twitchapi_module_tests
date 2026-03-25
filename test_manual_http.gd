extends SceneTree

func _init():
	print("Starting manual HTTP test...")
	var secrets = {}
	var f = FileAccess.open("res://secrets.json", FileAccess.READ)
	if f:
		var json = JSON.new()
		if json.parse(f.get_as_text()) == OK:
			secrets = json.get_data()
			
	if secrets.is_empty():
		print("No secrets")
		quit()
		return

	var cert = X509Certificate.new()
	var load_err = cert.load("res://ca-certificates.crt")
	print("Cert load err: ", load_err)

	var http = HTTPClient.new()
	var err = http.connect_to_host("api.twitch.tv", 443, TLSOptions.client(cert))
	print("connect_to_host: ", err)
	
	while http.get_status() == HTTPClient.STATUS_CONNECTING or http.get_status() == HTTPClient.STATUS_RESOLVING:
		http.poll()
		OS.delay_msec(50)
		
	print("Status after connect loop: ", http.get_status())
	if http.get_status() != HTTPClient.STATUS_CONNECTED:
		quit()
		return
		
	var headers = [
		"Authorization: Bearer " + secrets.access_token,
		"Client-Id: " + secrets.client_id
	]
	
	err = http.request(HTTPClient.METHOD_GET, "/helix/users?login=blazium_engine", headers)
	print("request: ", err)
	
	while http.get_status() == HTTPClient.STATUS_REQUESTING:
		http.poll()
		OS.delay_msec(50)
		
	print("Status after request loop: ", http.get_status())
	print("Response Code: ", http.get_response_code())
	
	while http.get_status() == HTTPClient.STATUS_BODY:
		http.poll()
		var chunk = http.read_response_body_chunk()
		if chunk.size() > 0:
			print("Got chunk size: ", chunk.size())
		OS.delay_msec(50)
		
	print("Final Status: ", http.get_status())
	quit()
