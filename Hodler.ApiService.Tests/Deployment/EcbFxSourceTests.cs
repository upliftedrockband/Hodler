using System.IO.Compression;
using System.Net;
using System.Text;
using Hodler.PriceHistoryImport.Sources;

namespace Hodler.ApiService.Tests.Deployment;

public class EcbFxSourceTests
{
    [Fact]
    public async Task GetDailyRatesAsync_ParsesTheSingleCsvDownloadAndReusesIt()
    {
        var handler = new CsvHandler(
            "Date,USD,NOK,CHF\n"
                + "2026-12-19,1.10,10.5,N/A\n"
                + "2026-12-21,1.11,10.6,0.94\n"
        );
        using var client = new CachedHttpClient(
            Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N")),
            useCache: false,
            handler: handler,
            retryDelay: _ => TimeSpan.Zero
        );
        var source = new EcbFxSource(client);

        var nok = await source.GetDailyRatesAsync(
            "NOK",
            new DateOnly(2026, 12, 20),
            new DateOnly(2026, 12, 21)
        );
        var chf = await source.GetDailyRatesAsync(
            "CHF",
            new DateOnly(2026, 12, 19),
            new DateOnly(2026, 12, 21)
        );

        Assert.Equal(
            new Dictionary<DateOnly, decimal> { [new DateOnly(2026, 12, 21)] = 10.6m },
            nok
        );
        Assert.Equal(
            new Dictionary<DateOnly, decimal> { [new DateOnly(2026, 12, 21)] = 0.94m },
            chf
        );
        Assert.Equal(1, handler.Calls);
    }

    private static byte[] Zip(string body)
    {
        using var stream = new MemoryStream();
        using (var archive = new ZipArchive(stream, ZipArchiveMode.Create, leaveOpen: true))
        {
            var entry = archive.CreateEntry("eurofxref-hist.csv");
            using var writer = new StreamWriter(entry.Open(), Encoding.UTF8);
            writer.Write(body);
        }

        return stream.ToArray();
    }

    private sealed class CsvHandler(string body) : HttpMessageHandler
    {
        public int Calls { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            Calls++;
            return Task.FromResult(
                new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new ByteArrayContent(Zip(body)),
                }
            );
        }
    }
}
