namespace WebsiteYTe.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;
    using System.Data.Entity.Spatial;

    public partial class MedicalRecords
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public MedicalRecords()
        {
            DiagnosticScans = new HashSet<DiagnosticScans>();
        }

        [Key]
        public int RecordId { get; set; }

        public int AppointmentId { get; set; }

        [StringLength(2000)]
        public string DiagnosisNotes { get; set; }

        [StringLength(2000)]
        public string Prescription { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedAt { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime? UpdatedAt { get; set; }

        public bool IsLocked { get; set; }

        public virtual Appointments Appointments { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<DiagnosticScans> DiagnosticScans { get; set; }
    }
}
