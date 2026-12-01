namespace Hodler.Contracts.Meta;

/// <summary>
/// The version of the running Hodler API. The self-hosted web client renders
/// this number instead of its own bundle version, so both always agree.
/// </summary>
public class VersionResponse
{
    public string Version { get; set; } = string.Empty;
}
