using BusinessLayer;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using VehicleRentalManagmentSystem.Global;

namespace VehicleRentalManagmentSystem.Login
{
    public partial class frmLogin : Form
    {
        public frmLogin()
        {
            InitializeComponent();
        }

        private void frmLogin_Load(object sender, EventArgs e)
        {
            // only the username is remembered, never the password
            string Username = clsGlobal.GetStoredUsername();

            if (!string.IsNullOrEmpty(Username))
                txtUsername.Text = Username;
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            // find the user by username and check the given password against the stored hash
            clsUsers User = clsUsers.Login(txtUsername.Text.Trim(), txtPassword.Text.Trim());

            if (User != null)
            {
                if (chkRememberMe.Checked)
                {
                    // if chkRememberMe is checked then remember the username
                    clsGlobal.RememberUsername(txtUsername.Text.Trim());
                }
                else
                {
                    // if chkRememberMe is unchecked then forget the stored username
                    clsGlobal.RememberUsername("");
                }

                // make the found user is the global user
                clsGlobal.CurrentUser = User;

                // hide login form
                this.Hide();

                // open the system
                frmMain frm = new frmMain();
                frm.Show();
            }
            else
            {
                txtPassword.Text = "";
                txtUsername.Focus();
                MessageBox.Show("Invalid Username/Password.", "Wrong Credintials", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
