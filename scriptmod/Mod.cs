using GDWeave;
using util.LexicalTransformer;

namespace adamantris.Cave;

/*
 The main entrypoint of your mod project
 This code here is invoked by GDWeave when loading your mod's DLL assembly, at runtime
*/

public class Mod : IMod
{
	public Mod(IModInterface mi)
	{
		// Load your mod's configuration file
		var config = new Config(mi.ReadConfig<ConfigFileSchema>());

		mi.RegisterScriptMod(
			new TransformationRuleScriptModBuilder()
				.ForMod(mi)
				// ? Named solely for debugging/logging purposes
				.Named("Cave PlayerData Patch")
				// ! Note the file extension will end in gdc NOT gd
				.Patching("res://Scenes/Singletons/playerdata.gdc")
				.AddRule(
					new TransformationRuleBuilder()
						// ! These names MUST be unique or your mod will throw an System.InvalidOperationException when loading !
						.Named("Change valid journal keys from constant to variable")
						.Do(Operation.ReplaceLast)
						.Matching(
							TransformationPatternFactory.CreateGdSnippetPattern(
								"""
								const DEFAULT_GUITAR_SHAPES = [
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
									[[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]],
								]
								const
								"""
							)
						)
						.With("var",
							indent: 0
						)
				)

				.Build()
		);
		mi.RegisterScriptMod(
			new TransformationRuleScriptModBuilder()
			.ForMod(mi)
			// ? Named solely for debugging/logging purposes
			.Named("Cave Sound Patches")
			// ! Note the file extension will end in gdc NOT gd
			.Patching("res://Scenes/Entities/Player/sound_manager.gdc")
			.AddRule(
				new TransformationRuleBuilder()
				// ! These names MUST be unique or your mod will throw an System.InvalidOperationException when loading !
				.Named("_play_sound Patch")
				.Do(Operation.Append)
				.Matching(
					TransformationPatternFactory.CreateGdSnippetPattern(
						"""
						if node.pitch_scale != pitch: node.pitch_scale = pitch
						"""
					)
				)
				.With(
					"""

					if get_node("/root/adamantrisCave").incave == true and not node.name in ["strum", "menu_a", "menu_b", "notification", "store_enter"]:
						node.bus = "Yapping"

					""",

					  indent: 1
				)
			)
			.AddRule(
				new TransformationRuleBuilder()
				// ! These names MUST be unique or your mod will throw an System.InvalidOperationException when loading !
				.Named("_construct_voice Patch")
				.Do(Operation.Append)
				.Matching(
					TransformationPatternFactory.CreateGdSnippetPattern(
						"""
						new.stream = Globals.voice_bank[voice][letter.to_upper()]
						new.pitch_scale = pitch
						"""
					)
				)
				.With(
					"""

					if get_node("/root/adamantrisCave").incave == true:
						new.bus = "Yapping"

					""",
					indent: 1
				)
			)

			.Build()
		);

	}

	public void Dispose()
	{
		// Post-injection cleanup (optional)
	}
}
