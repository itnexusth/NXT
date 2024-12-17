pageextension 60016 "NXT Sales Vat Card" extends "BWK Sales Vat Card"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter("BWK Sales Vat Report")
        {
            action("NXT Sales Vat")
            {
                ApplicationArea = All;
                Caption = 'NXT รายงานภาษีขาย';
                Promoted = true;
                PromotedCategory = Report;
                // PromotedIsBig = true;
                Image = PrintVAT;

                trigger OnAction()
                var
                    TaxReportHeader: Record "BWK Tax Report Header";
                    ReportSalesVat: Report "NXT Sales Vat";
                begin

                    Clear(ReportSalesVat);
                    TaxReportHeader.Reset();
                    TaxReportHeader.SetRange("BWK Tax Type", Rec."BWK Tax Type");
                    TaxReportHeader.SetRange("BWK Document No.", Rec."BWK Document No.");
                    TaxReportHeader.FindFirst();
                    ReportSalesVat.SetTableView(TaxReportHeader);
                    ReportSalesVat.Run();
                    Clear(ReportSalesVat);
                end;
            }
        }
    }

    var
        myInt: Integer;
}