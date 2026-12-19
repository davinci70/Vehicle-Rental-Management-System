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
using System.Windows.Forms.DataVisualization.Charting;

namespace VehicleRentalManagmentSystem.Dashboard
{
    public partial class frmDashboard : Form
    {
        public frmDashboard()
        {
            InitializeComponent();
        }

        private void frmDashboard_Load(object sender, EventArgs e)
        {
            _LoadData();
            _LoadChartsData();
        }

        void _LoadData()
        {
            lblCountBookings.Text = clsBookings.CountBookings().ToString();
            lblCountOnRent.Text = clsBookings.CountOnRent().ToString();
            lblCountReturns.Text = clsPayments.CountReturns().ToString();
            lblCountMaintenance.Text = clsMaintenances.CountUnderMaintenance().ToString(); 
        }

        void _LoadChartsData()
        {
            chart1.Series["Series1"].Points[0].SetValueY(clsVehicles.CountVehiclesByCategory("Sedan"));
            chart1.Series["Series1"].Points[1].SetValueY(clsVehicles.CountVehiclesByCategory("Pickup"));
            chart1.Series["Series1"].Points[2].SetValueY(clsVehicles.CountVehiclesByCategory("Motorcycles"));

            // revenue of the current month and the two before it
            for (int MonthsAgo = 0; MonthsAgo < 3; MonthsAgo++)
            {
                DateTime Month = DateTime.Now.AddMonths(-MonthsAgo);

                chart2.Series["Series2"].Points.AddXY(Month.ToString("MMMM"),
                    (double)clsPayments.GetNetRevenueForMonth(Month.Year, Month.Month));
            }
        }
    }
}
