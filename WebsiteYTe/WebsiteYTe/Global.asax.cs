using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;

namespace WebsiteYTe
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
        }
        protected void Application_Error(object sender, EventArgs e)
        {
            var ex = Server.GetLastError() as HttpException;
            if (ex != null && ex.WebEventCode == 3004) // RuntimeErrorPostTooLarge
            {
                Server.ClearError();
                string id = Request.QueryString["appointmentId"];
                Response.Redirect("~/FrmRecord.aspx?appointmentId=" + HttpUtility.UrlEncode(id) + "&toolarge=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}