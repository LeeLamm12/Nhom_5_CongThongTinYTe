namespace WebsiteYTe.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;
    using System.Data.Entity.Spatial;

    public partial class Appointments
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Appointments()
        {
            MedicalRecords = new HashSet<MedicalRecords>();
        }

        [Key]
        public int AppointmentId { get; set; }

        public int PatientId { get; set; }

        public int DoctorId { get; set; }

        public int ServiceId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime ScheduledAt { get; set; }

        [Required]
        [StringLength(20)]
        public string Status { get; set; }

        [StringLength(500)]
        public string Notes { get; set; }

        [StringLength(300)]
        public string CancelReason { get; set; }

        [StringLength(10)]
        public string CancelledBy { get; set; }

        public virtual Doctors Doctors { get; set; }

        public virtual Patient Patients { get; set; }

        public virtual Services Services { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<MedicalRecords> MedicalRecords { get; set; }
    }
}
