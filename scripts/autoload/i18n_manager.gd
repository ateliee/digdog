extends Node

func _ready():
	# Default to English if the system language isn't matched
	# Alternatively, try to match system language
	var system_lang = OS.get_locale_language()
	if system_lang == "ja":
		TranslationServer.set_locale("ja")
	else:
		TranslationServer.set_locale("en")

func set_language(lang_code: String):
	TranslationServer.set_locale(lang_code)
