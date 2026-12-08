namespace WebsiteYTe.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;
    using System.Data.Entity.Spatial;

    public partial class News
    {
        public int NewsId { get; set; }

        [Required]
        [StringLength(200)]
        public string Title { get; set; }

        [StringLength(500)]
        public string Summary { get; set; }

        [Required]
        public string Content { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime PostedAt { get; set; }

        public int AuthorUserId { get; set; }

        public virtual User Users { get; set; }
    }
}
