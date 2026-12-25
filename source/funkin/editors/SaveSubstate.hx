package funkin.editors;

import haxe.io.Path;
import haxe.io.Bytes;
import lime.ui.FileDialog;
#if lime_funkin
import lime.ui.FileDialogFilter;
#end

class SaveSubstate extends MusicBeatSubstate {
	public var saveOptions:Map<String, Bool>;
	public var options:SaveSubstateData;

	public var data:String;

	public var cam:FlxCamera;

	public function new(data:String, ?options:SaveSubstateData, ?saveOptions:Map<String, Bool>) {
		super();
		this.data = data;

		if (saveOptions == null)
			saveOptions = [];
		this.saveOptions = saveOptions;

		if (options != null)
			this.options = options;
	}

	public override function create() {
		super.create();

		#if ios
		MobileUtil.save(options.defaultSaveFile, options.saveExt.getDefault(Path.extension(options.defaultSaveFile)), data);
		//will stay because can magically work later.
		var fileDialog = new FileDialog();
		fileDialog.onCancel.add(function() close());
		fileDialog.onSave.add(function(str) {
			close();
		});

		var fileBytes = Bytes.ofString(data);
		fileDialog.save(fileBytes, options.saveExt.getDefault(Path.extension(options.defaultSaveFile)), options.defaultSaveFile);
		#elseif android
		var fileName = (options != null && options.defaultSaveFile != null) ? options.defaultSaveFile : "exported_file.json";
		
		// Pega o caminho ativo atual (Data, Media ou Memória Interna)
		var baseDir = Sys.getCwd();
		if (baseDir == null || baseDir == "") {
			baseDir = Paths.getAssetsRoot();
		}

		// Corrige o bug do port que corta o /0/ quando está no modo Memória Interna
		if (baseDir == "/storage/emulated" || baseDir == "/storage/emulated/") {
			baseDir = "/storage/emulated/0/.CodenameEngine/";
		} else if (StringTools.startsWith(baseDir, "/storage/emulated/") && !StringTools.startsWith(baseDir, "/storage/emulated/0/")) {
			baseDir = StringTools.replace(baseDir, "/storage/emulated/", "/storage/emulated/0/");
		}

		if (!StringTools.endsWith(baseDir, "/") && !StringTools.endsWith(baseDir, "\\")) {
			baseDir += "/";
		}

		var exportPath = baseDir + "exports/" + fileName;
		CoolUtil.safeSaveFile(exportPath, data);
		Logs.trace('Exported file to: ' + exportPath, INFO);
		close();
		#else
		#if lime_funkin
		FileDialog.saveFile(FlxG.stage.window, "Save File", (fileName:String, activeFilter:FileDialogFilter) -> {
			CoolUtil.safeSaveFile(fileName, data);
			close();
		}, [new FileDialogFilter("Specified File Extension", options.saveExt.getDefault(Path.extension(options.defaultSaveFile)))],
			options.defaultSaveFile);
		#else
		var fileDialog = new FileDialog();
		fileDialog.onCancel.add(function() close());
		fileDialog.onSelect.add(function(str) {
			CoolUtil.safeSaveFile(str, data);
			close();
		});
		fileDialog.browse(SAVE, options.saveExt.getDefault(Path.extension(options.defaultSaveFile)), options.defaultSaveFile);
		#end
		#end
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
		parent.persistentUpdate = false;
	}
}

typedef SaveSubstateData = {
	var ?defaultSaveFile:String;
	var ?saveExt:String;
}
