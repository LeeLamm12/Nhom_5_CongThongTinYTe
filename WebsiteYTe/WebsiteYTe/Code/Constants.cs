namespace WebsiteYTe.Code
{
    public static class Roles { public const string Patient = "Patient", Doctor = "Doctor", Admin = "Admin"; }
    public static class AppointmentStatus { public const string Pending = "Pending", Confirmed = "Confirmed", Completed = "Completed", Cancelled = "Cancelled"; }
    public static class ScanStatus { public const string PendingReview = "PendingReview", Approved = "Approved", Rejected = "Rejected"; }
    public static class CancelledBy { public const string Patient = "Patient", Doctor = "Doctor", System = "System"; }
}
