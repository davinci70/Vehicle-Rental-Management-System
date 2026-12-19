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

namespace VehicleRentalManagmentSystem.Returns
{
    public partial class frmReturnVehicle : Form
    {
        public frmReturnVehicle(clsBookings Booking, clsPayments payment)
        {
            InitializeComponent();

            _Booking = Booking;
            _Payment = payment;
        }

        clsBookings _Booking;
        clsPayments _Payment;
        clsReturnAndUpdate _Return = new clsReturnAndUpdate();

        private void frmReturnVehicle_Load(object sender, EventArgs e)
        {
            dtpReturnDate.Value = DateTime.Now;
            txtActualTotalDueAmount.Text = ((dtpReturnDate.Value.Date - _Booking.StartDate.Date).Days * _Booking.PricePerDay).ToString();
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            if (!this.ValidateChildren())
            {
                //Here we dont continue becuase the form is not valid
                MessageBox.Show("Some fields are not valid!, put the mouse over the red icon(s) to see the error", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            if (dtpReturnDate.Value.Date < _Booking.StartDate.Date)
            {
                MessageBox.Show("The return date cannot be before the rental start date.", "Invalid Date",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            byte ActualRentalDays;
            if (!byte.TryParse(txtActualRentalDays.Text.Trim(), out ActualRentalDays))
            {
                MessageBox.Show("The number of rental days must be a whole number between 0 and 255.", "Invalid Rental Days",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtActualRentalDays.Focus();
                return;
            }

            int ConsumedMilage;
            if (!int.TryParse(txtConsumedMilage.Text.Trim(), out ConsumedMilage))
            {
                MessageBox.Show("The consumed mileage must be a whole number.", "Invalid Mileage",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtConsumedMilage.Focus();
                return;
            }

            decimal ActualTotalDueAmount;
            if (!decimal.TryParse(txtActualTotalDueAmount.Text.Trim(), out ActualTotalDueAmount))
            {
                MessageBox.Show("The total due amount must be a number.", "Invalid Amount",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtActualTotalDueAmount.Focus();
                return;
            }

            decimal AdditionalCharges = 0;
            if (!string.IsNullOrWhiteSpace(txtAdditionalCharges.Text) &&
                !decimal.TryParse(txtAdditionalCharges.Text.Trim(), out AdditionalCharges))
            {
                MessageBox.Show("The additional charges must be a number.", "Invalid Amount",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtAdditionalCharges.Focus();
                return;
            }

            _Return.ActualReturnDate = dtpReturnDate.Value;
            _Return.ActualRentalDays = ActualRentalDays;
            _Return.ConsumedMilage = ConsumedMilage;

            if (!string.IsNullOrWhiteSpace(txtFinalCheckNotes.Text))
                _Return.FinalCheckNotes = txtFinalCheckNotes.Text;
            else
                _Return.FinalCheckNotes = "No Notes";

            _Return.AdditionalCharges = AdditionalCharges;
            _Return.ActualTotalDueAmount = ActualTotalDueAmount;
            _Return.CreatedByUserID = clsGlobal.CurrentUser.UserID;

            _Return.InitialPaidTotalDueAmount = _Payment.InitialPaidTotalDueAmount;
            _Return.VehicleID = _Booking.VehicleID;
            _Return.Milage = _Booking.VehicleInfo == null ? null : _Booking.VehicleInfo.Milage;
            _Return.PaymentID = _Payment.PaymentID;
            _Return.BookingID = _Booking.BookingID;

            if (_Return.Save())
            {
                MessageBox.Show("Data Saved Successfully", "Saved",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);

                btnSave.Enabled = false;
            }
            else
            {
                MessageBox.Show("Failed to save data", "Failed",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void dtpReturnDate_ValueChanged(object sender, EventArgs e)
        {
            if (dtpReturnDate.Value.Date == _Booking.EndDate.Date)
            {
                txtActualRentalDays.Text = _Booking.ActualRentalDays().ToString();
                txtActualTotalDueAmount.Text = _Booking.InitialTotalDueAmount.ToString();
            }
            else
            {
                txtActualRentalDays.Text = (dtpReturnDate.Value.Date - _Booking.StartDate.Date).Days.ToString();
                txtActualTotalDueAmount.Text = ((dtpReturnDate.Value.Date - _Booking.StartDate.Date).Days * _Booking.PricePerDay).ToString();
            }               
        }

        private void txtAdditionalCharges_KeyPress(object sender, KeyPressEventArgs e)
        {
            e.Handled = !char.IsDigit(e.KeyChar) && !char.IsControl(e.KeyChar) && e.KeyChar != '-';
        }

        private void txtAdditionalCharges_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                decimal AdditionalCharges;
                decimal CurrentTotal;

                if (decimal.TryParse(txtAdditionalCharges.Text.Trim(), out AdditionalCharges) &&
                    decimal.TryParse(txtActualTotalDueAmount.Text.Trim(), out CurrentTotal))
                    txtActualTotalDueAmount.Text = (CurrentTotal + AdditionalCharges).ToString();
            }
        }

        private void txtConsumedMilage_Validating(object sender, CancelEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtConsumedMilage.Text))
            {
                e.Cancel = true;
                errorProvider1.SetError(txtConsumedMilage, "This field is required");
            }
            else
            {
                errorProvider1.SetError(txtConsumedMilage, null);
            }
        }

    }
}
