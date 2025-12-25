using System.Text.Json.Serialization;

namespace adamantris.Cave;

public class Config(ConfigFileSchema configFile)
{
	[JsonInclude]
	public bool infiniteChatRange = configFile.infiniteChatRange;
}
