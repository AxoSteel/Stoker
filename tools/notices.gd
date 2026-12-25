extends SceneTree
# Export the notices for the actual engine used by the build.
func _initialize():
	var f = FileAccess.open("res://build/Godot-LICENSE.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	f.store_line("\nThird-party components\n")
	for item in Engine.get_copyright_info():
		f.store_line(item.name)
		for part in item.parts:
			for copyright in part.copyright:
				f.store_line("    "+copyright)
			f.store_line("    License: "+part.license)
	var licenses = Engine.get_license_info()
	for key in licenses:
		f.store_line("\n"+key+"\n")
		f.store_line(licenses[key])
	f.close()
	quit()
