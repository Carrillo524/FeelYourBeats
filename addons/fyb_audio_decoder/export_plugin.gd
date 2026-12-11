@tool
extends EditorPlugin

var _export_plugin: FybAudioDecoderExportPlugin = null


func _enter_tree() -> void:
	_export_plugin = FybAudioDecoderExportPlugin.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	if _export_plugin != null:
		remove_export_plugin(_export_plugin)
		_export_plugin = null


class FybAudioDecoderExportPlugin extends EditorExportPlugin:
	const PLUGIN_NAME: String = "FybAudioDecoder"

	func _supports_platform(p_platform: EditorExportPlatform) -> bool:
		return p_platform is EditorExportPlatformAndroid

	func _get_android_libraries(_p_platform: EditorExportPlatform, p_debug: bool) -> PackedStringArray:
		if p_debug:
			return PackedStringArray(["fyb_audio_decoder/bin/debug/fyb_audio_decoder-debug.aar"])
		return PackedStringArray(["fyb_audio_decoder/bin/release/fyb_audio_decoder-release.aar"])

	func _get_name() -> String:
		return PLUGIN_NAME
