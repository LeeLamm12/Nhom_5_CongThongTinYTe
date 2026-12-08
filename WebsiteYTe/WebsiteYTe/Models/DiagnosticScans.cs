namespace WebsiteYTe.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;
    using System.Data.Entity.Spatial;

    public partial class DiagnosticScans
    {
        [Key]
        public int ScanId { get; set; }

        public int RecordId { get; set; }

        [Required]
        [StringLength(200)]
        public string ImagePath { get; set; }

        [Required]
        [StringLength(100)]
        public string AiLabel { get; set; }

        public double Confidence { get; set; }

        [Required]
        [StringLength(20)]
        public string Status { get; set; }

        [StringLength(1000)]
        public string DoctorConclusion { get; set; }

        [StringLength(500)]
        public string RejectReason { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime ScannedAt { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime? ReviewedAt { get; set; }

        public virtual MedicalRecords MedicalRecords { get; set; }
    }
}
