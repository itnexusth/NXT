pageextension 60018 "NXT Posted Sales Invoice" extends "Posted Sales Invoice"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addbefore("BWK AR Voucher Posted")
        {
            action("NXT Sales Invoice")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Invoice Preprint';
                Image = PrintReport;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category6;
                trigger OnAction()
                var
                    RecSalesInvHeader: Record "Sales Invoice Header";
                begin
                    RecSalesInvHeader.RESET;
                    RecSalesInvHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT-Report Sales Inv Posted", TRUE, TRUE, RecSalesInvHeader);
                end;
            }
        }
    }

    var
        myInt: Integer;
}