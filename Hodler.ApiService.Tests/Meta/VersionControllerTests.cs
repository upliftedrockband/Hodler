using Hodler.ApiService.Meta;
using Hodler.Contracts.Meta;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Tests.Meta;

public class VersionControllerTests
{
    [Fact]
    public void GetVersion_ReportsTheApiVersionTheSwaggerDocumentUses()
    {
        var controller = new VersionController();

        var result = Assert.IsType<OkObjectResult>(controller.GetVersion());
        var response = Assert.IsType<VersionResponse>(result.Value);

        Assert.Equal(ServiceConstants.ApiVersion, response.Version);
    }
}
