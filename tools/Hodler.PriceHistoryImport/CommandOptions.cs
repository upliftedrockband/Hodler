internal sealed class CommandOptions
{
    private readonly Dictionary<string, string?> _values = new(StringComparer.OrdinalIgnoreCase);

    private CommandOptions(string command)
    {
        Command = command;
    }

    public string Command { get; }

    public static CommandOptions Parse(string[] args)
    {
        if (args.Length == 0)
            throw new ArgumentException(
                "Expected a command: build, import, export or verify. Run without arguments for usage."
            );

        var options = new CommandOptions(args[0].ToLowerInvariant());

        for (var index = 1; index < args.Length; index++)
        {
            var argument = args[index];

            if (!argument.StartsWith("--", StringComparison.Ordinal))
                throw new ArgumentException($"Unexpected argument '{argument}'.");

            var key = argument[2..];

            if (index + 1 < args.Length && !args[index + 1].StartsWith("--", StringComparison.Ordinal))
            {
                options._values[key] = args[++index];
            }
            else
            {
                options._values[key] = "true";
            }
        }

        return options;
    }

    public string? Get(string name) =>
        _values.TryGetValue(name, out var value) ? value : null;

    public bool Has(string name) => _values.ContainsKey(name);

    public bool IsTrue(string name) =>
        bool.TryParse(Get(name), out var value) && value;

    public DateOnly? GetDate(string name) =>
        Get(name) is { } raw && DateOnly.TryParse(raw, out var value)
            ? value
            : null;

    public int GetInt(string name, int defaultValue) =>
        Get(name) is { } raw && int.TryParse(raw, out var value) ? value : defaultValue;
}
