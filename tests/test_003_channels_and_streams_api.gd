extends AutoworkTest

var secrets = {}

func _before_all():
	var f = FileAccess.open("res://secrets.json", FileAccess.READ)
	if f:
		var json = JSON.new()
		if json.parse(f.get_as_text()) == OK:
			secrets = json.get_data()

func test_004_fetch_channels_api():
	if secrets.is_empty():
		pending("Requires secrets.json containing valid Twitch API keys.")
		return
		
	TwitchAPI.configure(secrets.client_id, secrets.access_token)
	var cert = X509Certificate.new()
	if cert.load("res://ca-certificates.crt") == OK:
		TwitchAPI.get_http_client().set_tls_options(TLSOptions.client(cert))
	
	watch_signals(TwitchAPI)
	
	# Let's request the channel information for a specific broadcaster ID
	var broadcaster_id = "141981764" # Twitch Dev profile
	TwitchAPI.get_channels().get_channel_information(broadcaster_id)
	
	var time_waited = 0.0
	var signal_state = [false]
	var response_payload = null
	
	var cb = func(sig, code, data):
		if sig == "channel_information_received":
			signal_state[0] = true
			response_payload = [sig, code, data]
			
	TwitchAPI.request_completed.connect(cb)
	
	while time_waited < 5.0 and not signal_state[0]:
		TwitchAPI.poll()
		await get_tree().create_timer(0.05).timeout
		time_waited += 0.05
		
	TwitchAPI.request_completed.disconnect(cb)
	assert_true(signal_state[0], "Signal 'request_completed' actively triggered.")
	
	if response_payload != null:
		var sig_name = response_payload[0]
		var response_code = response_payload[1]
		var response_data = response_payload[2]
		
		assert_eq(sig_name, "channel_information_received", "Signal name mapping channels.")
		assert_true(response_code == 200 or response_code == 201, "HTTP Response should be cleanly generated.")
		assert_not_null(response_data, "Payload must not be null.")
		if typeof(response_data) == TYPE_DICTIONARY:
			assert_true(response_data.has("data"), "Response must contain 'data' array natively.")

func test_005_fetch_streams_api():
	if secrets.is_empty():
		return
	
	TwitchAPI.configure(secrets.client_id, secrets.access_token)
	
	# Request streams querying standard games
	var params = {"first": 5}
	TwitchAPI.get_streams().get_streams(params)
	
	var time_waited = 0.0
	var signal_state = [false]
	var response_payload = null
	
	var cb = func(sig, code, data):
		if sig == "streams_received":
			signal_state[0] = true
			response_payload = [sig, code, data]
			
	TwitchAPI.request_completed.connect(cb)
	
	while time_waited < 5.0 and not signal_state[0]:
		TwitchAPI.poll()
		await get_tree().create_timer(0.05).timeout
		time_waited += 0.05
		
	TwitchAPI.request_completed.disconnect(cb)
	assert_true(signal_state[0], "Signal 'request_completed' actively triggered.")
	
	if response_payload != null:
		var sig_name = response_payload[0]
		var response_code = response_payload[1]
		
		assert_eq(sig_name, "streams_received", "Signal name matching streams retrieval.")
		assert_true(response_code == 200 or response_code == 201, "HTTP OK expected")
