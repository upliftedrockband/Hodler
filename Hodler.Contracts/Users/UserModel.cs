namespace Hodler.Contracts.Users
{
    public class UserModel
    {
        public string Email { get; set; } = null!;
        public bool IsAuthenticated { get; set; }
    }
}