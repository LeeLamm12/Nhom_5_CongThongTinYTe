namespace WebsiteYTe
{
    public partial class FrmAdminUsers
    {
        protected global::System.Web.UI.WebControls.Label lblMsg;
        protected global::System.Web.UI.WebControls.TextBox txtSearch;
        protected global::System.Web.UI.WebControls.DropDownList ddlRoleFilter;
        protected global::System.Web.UI.WebControls.DropDownList ddlLockFilter;
        protected global::System.Web.UI.WebControls.Button btnFilter;
        protected global::System.Web.UI.WebControls.GridView gvUsers;
        protected global::System.Web.UI.WebControls.Label lblFormTitle;
        protected global::System.Web.UI.WebControls.HiddenField hfEditUserId;
        protected global::System.Web.UI.WebControls.Label lblFullName;
        protected global::System.Web.UI.WebControls.TextBox txtFullName;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvFullName;
        protected global::System.Web.UI.WebControls.Label lblEmail;
        protected global::System.Web.UI.WebControls.TextBox txtEmail;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvEmail;
        protected global::System.Web.UI.WebControls.RegularExpressionValidator revEmail;
        protected global::System.Web.UI.WebControls.Label lblTempPassword;
        protected global::System.Web.UI.WebControls.TextBox txtTempPassword;
        protected global::System.Web.UI.WebControls.RequiredFieldValidator rfvTempPassword;
        protected global::System.Web.UI.WebControls.RegularExpressionValidator revTempPassword;
        protected global::System.Web.UI.WebControls.Label lblDepartment;
        protected global::System.Web.UI.WebControls.DropDownList ddlDepartment;
        protected global::System.Web.UI.WebControls.Label lblSpecialty;
        protected global::System.Web.UI.WebControls.TextBox txtSpecialty;
        protected global::System.Web.UI.WebControls.Label lblLicense;
        protected global::System.Web.UI.WebControls.TextBox txtLicense;
        protected global::System.Web.UI.WebControls.Label lblAvatar;
        protected global::System.Web.UI.WebControls.FileUpload fuAvatar;
        protected global::System.Web.UI.WebControls.Image imgAvatarPreview;
        protected global::System.Web.UI.WebControls.ValidationSummary vsDoctor;
        protected global::System.Web.UI.WebControls.Button btnSaveDoctor;
        protected global::System.Web.UI.WebControls.Button btnClear;
    }
}
