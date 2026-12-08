namespace WebsiteYTe.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;
    using System.Data.Entity.Spatial;

    public partial class Doctors
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Doctors()
        {
            Appointments = new HashSet<Appointments>();
        }

        [Key]
        public int DoctorId { get; set; }

        public int UserId { get; set; }

        public int DepartmentId { get; set; }

        [Required]
        [StringLength(100)]
        public string Specialty { get; set; }

        [Required]
        [StringLength(30)]
        public string LicenseNumber { get; set; }

        [StringLength(200)]
        public string AvatarPath { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Appointments> Appointments { get; set; }

        public virtual Departments Departments { get; set; }

        public virtual User Users { get; set; }
    }
}
