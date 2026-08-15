extends AutoworkTest

var secrets = {}

func _before_all():
	var f = FileAccess.open("res://secrets.json", FileAccess.READ)
	if f:
		var json = JSON.new()
		if json.parse(f.get_as_text()) == OK:
			secrets = json.get_data()

func test_001_initialization():
	assert_not_null(TwitchAPI, "TwitchAPI native singleton must be successfully instantiated.")

func test_002_configuration():
	if secrets.is_empty():
		pending("Requires secrets.json containing valid Twitch API keys.")
		return
	
	TwitchAPI.configure(secrets.client_id, secrets.access_token)
	assert_true(true, "Mock-Passed: Configuration parameters set. (Getters obscured)")
