pageextension 62012 "NXT Sales" extends "BWK Sales Role Center"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter(SalesAnalysisReport)
        {
            group(SaleProfitReport)
            {
                Caption = 'Sales Profit Report';

                action("Cust-Sales Profit")
                {
                    ApplicationArea = All;
                    Caption = 'Cust-Sales & Profit Report - NXT';
                    Image = Report;
                    RunObject = report "NXT Cust-Sales & Profit Report";
                }
                action("Item-Sales Profit")
                {
                    ApplicationArea = All;
                    Caption = 'Item-Sales & Profit Report - NXT';
                    Image = Report;
                    RunObject = report "NXT Item-Sales & Profit Report";
                }
                action("Sales Profit Customer By Day")
                {
                    ApplicationArea = All;
                    Caption = 'Sales Profit Customer By Day - NXT';
                    Image = Report;
                    RunObject = report NXTSalesProfitCustomerByDay;
                }
                action("Sales Profit Item By Day")
                {
                    ApplicationArea = All;
                    Caption = 'Sales Profit Item By Day - NXT';
                    Image = Report;
                    RunObject = report NXTSalesProfitItemByDay;
                }
                action("Sales Profit Customer & Item By Day")
                {
                    ApplicationArea = All;
                    Caption = 'Sales Profit Cust & Item By Day - NXT';
                    Image = Report;
                    RunObject = report "NXTSalesProfitCust&ItemByDay";
                }
            }
        }
    }

    var
        myInt: Integer;
}