extends AutoworkTest

var secrets = {}

func _before_all():
	var f = FileAccess.open("res://secrets.json", FileAccess.READ)
	if f:
		var json = JSON.new()
		if json.parse(f.get_as_text()) == OK:
			secrets = json.get_data()

func test_003_fetch_users_api():
	if secrets.is_empty():
		pending("Requires secrets.json containing valid Twitch API keys.")
		return
		
	TwitchAPI.configure(secrets.client_id, secrets.access_token)
	var cert = X509Certificate.new()
	if cert.load("res://ca-certificates.crt") == OK:
		TwitchAPI.get_http_client().set_tls_options(TLSOptions.client(cert))
	
	watch_signals(TwitchAPI)
	
	var params = {"login": ["blazium_engine"]}
	TwitchAPI.get_users().get_users(params)
	
	var time_waited = 0.0
	var signal_state = [false]
	var response_payload = null
	
	var cb = func(sig, code, data):
		print("!!!!! LAMBDA RECEIVED: ", sig, " Code: ", code)
		if sig == "users_received":
			signal_state[0] = true
			response_payload = [sig, code, data]
			print("!!!!! SET SIGNAL STATE: ", signal_state[0])
			
	TwitchAPI.request_completed.connect(cb)
	
	while time_waited < 5.0 and not signal_state[0]:
		TwitchAPI.poll()
		await get_tree().create_timer(0.05).timeout
		time_waited += 0.05
		
	assert_true(signal_state[0], "Signal 'request_completed' actively triggered tracking poll loops natively.")
	
	if response_payload != null:
		var sig_name = response_payload[0]
		var response_code = response_payload[1]
		var response_data = response_payload[2]
		
		assert_eq(sig_name, "users_received", "Signal name must match get_users request tag natively.")
		assert_true(response_code == 200 or response_code == 201, "HTTP Response should be cleanly generated.")
		assert_not_null(response_data, "Payload must not be null.")
		if typeof(response_data) == TYPE_DICTIONARY:
			assert_true(response_data.has("data"), "Response must contain 'data' array natively.")
			assert_gt(response_data["data"].size(), 0, "Users mapped successfully tracking endpoints.")
