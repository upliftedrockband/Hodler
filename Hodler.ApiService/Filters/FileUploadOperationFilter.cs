using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Hodler.ApiService.Filters;

internal class FileUploadOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        var fileParams = context.MethodInfo.GetParameters()
            .Where(p => typeof(IFormFile).IsAssignableFrom(p.ParameterType))
            .ToList();

        if (fileParams.Count == 0)
            return;

        foreach (var param in fileParams)
        {
            var existingParam = operation.Parameters
                .FirstOrDefault(p => string.Equals(p.Name, param.Name, StringComparison.OrdinalIgnoreCase));
            if (existingParam is not null)
                operation.Parameters.Remove(existingParam);
        }

        operation.RequestBody = new OpenApiRequestBody
        {
            Content =
            {
                ["multipart/form-data"] = new OpenApiMediaType
                {
                    Schema = new OpenApiSchema
                    {
                        Type = "object",
                        Properties = fileParams.ToDictionary(
                            p => p.Name!,
                            _ => new OpenApiSchema { Type = "string", Format = "binary" })
                    }
                }
            }
        };
    }
}
