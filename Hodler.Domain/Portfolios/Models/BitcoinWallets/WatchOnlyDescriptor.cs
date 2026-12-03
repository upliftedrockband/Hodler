using System.Text.RegularExpressions;
using NBitcoin;
using NBitcoin.DataEncoders;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// A watch-only Bitcoin wallet import: an output descriptor (for example the BitBox app's
/// <c>Descriptor (wpkh)</c>) or a bare extended public key.
/// </summary>
/// <remarks>
/// The value never contains a private key, so it can safely be stored and used to derive the
/// wallet's public addresses. Descriptors and keys for networks other than Bitcoin mainnet are
/// rejected because Hodler's blockchain provider only indexes mainnet. Bare extended public keys
/// are interpreted through their SLIP-132 prefix: <c>zpub</c> for native SegWit, <c>ypub</c> for
/// wrapped SegWit and <c>xpub</c> as native SegWit (the format BitBox exports for its standard
/// accounts). Only the key-path form of a Taproot descriptor is supported.
/// </remarks>
public sealed partial class WatchOnlyDescriptor
{
    /// <summary>
    /// Number of consecutive unused addresses that ends an address scan, as recommended by BIP44.
    /// </summary>
    public const int GapLimit = 20;

    private static readonly string[] DescriptorPrefixes =
    [
        "sh(wpkh(",
        "wpkh(",
        "pkh(",
        "tr(",
        "wsh(",
        "sh(",
    ];

    private static readonly byte[] XpubVersion = [0x04, 0x88, 0xB2, 0x1E];
    private static readonly byte[] YpubVersion = [0x04, 0x9D, 0x7C, 0xB2];
    private static readonly byte[] ZpubVersion = [0x04, 0xB2, 0x47, 0x46];

    private readonly ExtPubKey _key;
    private readonly ScriptPubKeyType _scriptType;
    private readonly PathKind _pathKind;

    private WatchOnlyDescriptor(
        string value,
        ExtPubKey key,
        ScriptPubKeyType scriptType,
        PathKind pathKind,
        bool usesReceiveChain,
        bool usesChangeChain
    )
    {
        Value = value;
        _key = key;
        _scriptType = scriptType;
        _pathKind = pathKind;
        UsesReceiveChain = usesReceiveChain;
        UsesChangeChain = usesChangeChain;
        Branches = usesReceiveChain
            ? (usesChangeChain ? [0, 1] : [0])
            : [1];
    }

    /// <summary>
    /// The descriptor or extended public key exactly as the user supplied it.
    /// </summary>
    public string Value { get; }

    /// <summary>
    /// Whether the descriptor describes the external (receive) address chain.
    /// </summary>
    public bool UsesReceiveChain { get; }

    /// <summary>
    /// Whether the descriptor describes the internal (change) address chain.
    /// </summary>
    public bool UsesChangeChain { get; }

    /// <summary>
    /// The address chains that must be scanned, using <c>0</c> for receive and <c>1</c> for change.
    /// </summary>
    public IReadOnlyList<int> Branches { get; }

    /// <summary>
    /// The wallet's first address, used as its primary address before the full range is discovered.
    /// </summary>
    public string PrimaryAddress => DeriveAddress(Branches[0], 0);

    /// <summary>
    /// Parses a descriptor or extended public key.
    /// </summary>
    /// <exception cref="ArgumentException">The value is not a supported watch-only descriptor.</exception>
    public static WatchOnlyDescriptor Parse(string value)
    {
        if (!TryParse(value, out var descriptor))
            throw new ArgumentException(
                $"Invalid watch-only descriptor for provided value ({value}).",
                nameof(value)
            );

        return descriptor!;
    }

    /// <summary>
    /// Tries to parse a descriptor or extended public key without throwing.
    /// </summary>
    public static bool TryParse(string? value, out WatchOnlyDescriptor? descriptor)
    {
        descriptor = null;

        if (string.IsNullOrWhiteSpace(value))
            return false;

        try
        {
            return LooksLikeDescriptor(value)
                ? TryCreateFromDescriptor(value, out descriptor)
                : TryCreateFromBareKey(value, out descriptor);
        }
        catch
        {
            descriptor = null;
            return false;
        }
    }

    /// <summary>
    /// Returns whether a value looks like a watch-only import (a descriptor or an extended public
    /// key), even when it is malformed. Used to return a useful validation error instead of a
    /// generic invalid-address message.
    /// </summary>
    public static bool LooksLikeWatchOnly(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return false;

        return LooksLikeDescriptor(value) || BareKeyRegex().IsMatch(value);
    }

    /// <summary>
    /// Derives the address at <paramref name="index"/> on the supplied chain.
    /// </summary>
    /// <param name="branch">The chain: <c>0</c> for receive, <c>1</c> for change.</param>
    /// <param name="index">The non-hardened address index.</param>
    public string DeriveAddress(int branch, int index)
    {
        if (branch is not (0 or 1))
            throw new ArgumentOutOfRangeException(nameof(branch), branch, "The chain must be 0 or 1.");
        if (index < 0)
            throw new ArgumentOutOfRangeException(nameof(index), index, "The address index cannot be negative.");
        if (branch == 0 && !UsesReceiveChain)
            throw new ArgumentOutOfRangeException(nameof(branch), branch, "The descriptor has no receive chain.");
        if (branch == 1 && !UsesChangeChain)
            throw new ArgumentOutOfRangeException(nameof(branch), branch, "The descriptor has no change chain.");

        var derived = _pathKind switch
        {
            PathKind.Multipath => _key.Derive((uint)branch).Derive((uint)index),
            PathKind.Receive => _key.Derive(0).Derive((uint)index),
            PathKind.Change => _key.Derive(1).Derive((uint)index),
            _ => throw new InvalidOperationException(
                $"Unsupported watch-only path for descriptor ({Value})."
            ),
        };

        return derived.PubKey.GetAddress(_scriptType, Network.Main).ToString();
    }

    private static bool TryCreateFromDescriptor(string input, out WatchOnlyDescriptor? descriptor)
    {
        descriptor = null;

        var clean = NormalizeDescriptorInput(ExtractDescriptor(input));
        if (clean.Length == 0)
            return false;

        // Ignore a trailing checksum or label: everything after the descriptor's last ')' is not
        // part of the address expression.
        var closingParenthesis = clean.LastIndexOf(')');
        if (closingParenthesis < 0)
            return false;
        clean = clean[..(closingParenthesis + 1)];

        if (!TryReadWrapper(clean, out var scriptType, out var inner))
            return false;

        // The origin ([fingerprint/path]) is metadata; the account key already captures the
        // derivation state needed to build the addresses.
        if (inner.StartsWith('['))
        {
            var originEnd = inner.IndexOf(']');
            if (originEnd < 0)
                return false;
            inner = inner[(originEnd + 1)..];
        }

        var match = KeyExpressionRegex().Match(inner);
        if (!match.Success)
            return false;

        if (!TryNormalizeExtendedPublicKey(match.Groups["key"].Value, out var normalizedKey, out _))
            return false;

        if (!TryParsePath(match.Groups["path"].Value, out var pathKind, out var usesReceive, out var usesChange))
            return false;

        descriptor = new WatchOnlyDescriptor(
            input.Trim(),
            new BitcoinExtPubKey(normalizedKey, Network.Main).ExtPubKey,
            scriptType,
            pathKind,
            usesReceive,
            usesChange
        );

        return true;
    }

    private static bool TryCreateFromBareKey(string input, out WatchOnlyDescriptor? descriptor)
    {
        descriptor = null;

        var matches = BareKeyRegex().Matches(input);
        if (matches.Count == 0)
            return false;

        var keyText = matches[matches.Count - 1].Value;
        if (!TryNormalizeExtendedPublicKey(keyText, out var normalizedKey, out var scriptType))
            return false;

        descriptor = new WatchOnlyDescriptor(
            input.Trim(),
            new BitcoinExtPubKey(normalizedKey, Network.Main).ExtPubKey,
            scriptType,
            PathKind.Multipath,
            usesReceiveChain: true,
            usesChangeChain: true
        );

        return true;
    }

    private static bool TryReadWrapper(
        string descriptor,
        out ScriptPubKeyType scriptType,
        out string inner
    )
    {
        scriptType = ScriptPubKeyType.Segwit;
        inner = string.Empty;

        if (descriptor.StartsWith("sh(wpkh(", StringComparison.Ordinal))
        {
            if (!descriptor.EndsWith("))", StringComparison.Ordinal))
                return false;

            scriptType = ScriptPubKeyType.SegwitP2SH;
            inner = descriptor["sh(wpkh(".Length..^2];
            return true;
        }

        if (descriptor.StartsWith("wpkh(", StringComparison.Ordinal))
        {
            if (!descriptor.EndsWith(')'))
                return false;

            scriptType = ScriptPubKeyType.Segwit;
            inner = descriptor["wpkh(".Length..^1];
            return true;
        }

        if (descriptor.StartsWith("pkh(", StringComparison.Ordinal))
        {
            if (!descriptor.EndsWith(')'))
                return false;

            scriptType = ScriptPubKeyType.Legacy;
            inner = descriptor["pkh(".Length..^1];
            return true;
        }

        if (descriptor.StartsWith("tr(", StringComparison.Ordinal))
        {
            if (!descriptor.EndsWith(')'))
                return false;

            scriptType = ScriptPubKeyType.TaprootBIP86;
            inner = descriptor["tr(".Length..^1];
            return true;
        }

        return false;
    }

    private static bool TryNormalizeExtendedPublicKey(
        string value,
        out string normalized,
        out ScriptPubKeyType defaultScriptType
    )
    {
        normalized = string.Empty;
        defaultScriptType = ScriptPubKeyType.Segwit;

        if (!ExtendedPublicKeyRegex().IsMatch(value))
            return false;

        var raw = Encoders.Base58Check.DecodeData(value);
        if (raw.Length != 78)
            return false;

        var version = raw.AsSpan(0, 4);
        if (version.SequenceEqual(ZpubVersion))
            defaultScriptType = ScriptPubKeyType.Segwit;
        else if (version.SequenceEqual(YpubVersion))
            defaultScriptType = ScriptPubKeyType.SegwitP2SH;
        else if (version.SequenceEqual(XpubVersion))
            defaultScriptType = ScriptPubKeyType.Segwit;
        else
            return false;

        var payload = (byte[])raw.Clone();
        XpubVersion.CopyTo(payload, 0);
        normalized = Encoders.Base58Check.EncodeData(payload);

        return true;
    }

    private static bool TryParsePath(
        string path,
        out PathKind pathKind,
        out bool usesReceiveChain,
        out bool usesChangeChain
    )
    {
        pathKind = PathKind.Multipath;
        usesReceiveChain = true;
        usesChangeChain = true;

        switch (path)
        {
            case "/<0;1>/*":
                return true;
            case "/0/*":
                pathKind = PathKind.Receive;
                usesChangeChain = false;
                return true;
            case "/1/*":
                pathKind = PathKind.Change;
                usesReceiveChain = false;
                return true;
            case "/*":
                pathKind = PathKind.Receive;
                usesChangeChain = false;
                return true;
            default:
                return false;
        }
    }

    private static string ExtractDescriptor(string value)
    {
        var start = -1;

        foreach (var prefix in DescriptorPrefixes)
        {
            var index = value.LastIndexOf(prefix, StringComparison.Ordinal);
            if (index < 0)
                continue;

            if (start < 0 || index < start)
                start = index;
        }

        return start < 0 ? string.Empty : value[start..];
    }

    private static bool LooksLikeDescriptor(string value) =>
        value.Contains("wpkh(", StringComparison.Ordinal)
        || value.Contains("pkh(", StringComparison.Ordinal)
        || value.Contains("tr(", StringComparison.Ordinal)
        || value.Contains("wsh(", StringComparison.Ordinal)
        || value.Contains("sh(", StringComparison.Ordinal);

    /// <summary>
    /// Removes whitespace and Markdown-style escaping (for example <c>\[</c>, <c>\]</c> and
    /// <c>\*</c>) that users can accidentally carry over when copying a descriptor from a chat or
    /// note. Neither character is valid inside a descriptor expression.
    /// </summary>
    private static string NormalizeDescriptorInput(string value) =>
        new(
            value
                .Where(character => !char.IsWhiteSpace(character) && character != '\\')
                .ToArray()
        );

    private enum PathKind
    {
        Multipath,
        Receive,
        Change,
    }

    [GeneratedRegex(@"^(?<key>[xtuvyz]pub[1-9A-HJ-NP-Za-km-z]+)(?<path>.*)$")]
    private static partial Regex KeyExpressionRegex();

    [GeneratedRegex(@"(?:xpub|ypub|zpub|tpub|upub|vpub)[1-9A-HJ-NP-Za-km-z]+")]
    private static partial Regex BareKeyRegex();

    [GeneratedRegex(@"^(?:xpub|ypub|zpub|tpub|upub|vpub)[1-9A-HJ-NP-Za-km-z]+$")]
    private static partial Regex ExtendedPublicKeyRegex();
}
