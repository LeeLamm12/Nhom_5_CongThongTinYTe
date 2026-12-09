namespace WebsiteYTe
{
    public partial class FrmRecord
    {
        protected global::System.Web.UI.WebControls.Label lblMsg;
        protected global::System.Web.UI.WebControls.Panel pnlNotFound;
        protected global::System.Web.UI.WebControls.Label lblNotFound;
        protected global::System.Web.UI.WebControls.Panel pnlRecord;
        protected global::System.Web.UI.WebControls.Label lblPatientName;
        protected global::System.Web.UI.WebControls.Label lblDateOfBirth;
        protected global::System.Web.UI.WebControls.Label lblBloodType;
        protected global::System.Web.UI.WebControls.Label lblDoctorName;
        protected global::System.Web.UI.WebControls.Label lblScheduledAt;
        protected global::System.Web.UI.WebControls.Label lblAppointmentStatus;
        protected global::System.Web.UI.WebControls.Panel pnlUnavailable;
        protected global::System.Web.UI.WebControls.Panel pnlRecordForm;
        protected global::System.Web.UI.WebControls.Label lblDiagnosisCaption;
        protected global::System.Web.UI.WebControls.TextBox txtDiagnosisNotes;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvDiagnosis;
        protected global::System.Web.UI.WebControls.Label lblPrescriptionCaption;
        protected global::System.Web.UI.WebControls.TextBox txtPrescription;
        protected global::System.Web.UI.WebControls.ValidationSummary vsRecord;
        protected global::System.Web.UI.WebControls.Button btnSaveRecord;
        protected global::System.Web.UI.WebControls.Panel pnlReadOnly;
        protected global::System.Web.UI.WebControls.Label lblDiagnosisReadOnly;
        protected global::System.Web.UI.WebControls.Label lblPrescriptionReadOnly;
        protected global::System.Web.UI.WebControls.Panel pnlUpload;
        protected global::System.Web.UI.WebControls.FileUpload fuImage;
        protected global::System.Web.UI.WebControls.Button btnUploadImage;
        protected global::System.Web.UI.WebControls.Panel pnlPreview;
        protected global::System.Web.UI.WebControls.Image imgPreview;
        protected global::System.Web.UI.WebControls.Button btnAnalyze;
        protected global::System.Web.UI.WebControls.Panel pnlScans;
        protected global::System.Web.UI.WebControls.GridView gvScans;
        protected global::System.Web.UI.WebControls.Panel pnlReview;
        protected global::System.Web.UI.WebControls.Label lblSelectedScan;
        protected global::System.Web.UI.WebControls.Label lblConclusionCaption;
        protected global::System.Web.UI.WebControls.TextBox txtConclusion;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvConclusion;
        protected global::System.Web.UI.WebControls.Label lblRejectReasonCaption;
        protected global::System.Web.UI.WebControls.TextBox txtRejectReason;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvRejectReason;
        protected global::System.Web.UI.WebControls.Button btnApprove;
        protected global::System.Web.UI.WebControls.Button btnReject;
        protected global::System.Web.UI.WebControls.Repeater rptHistory;
        protected global::System.Web.UI.WebControls.Label lblNoHistory;
    }
}
