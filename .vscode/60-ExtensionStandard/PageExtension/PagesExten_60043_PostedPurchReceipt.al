pageextension 60043 "NXT Posted Purchase Receipt" extends "Posted Purchase Receipt"
{
    PromotedActionCategories = 'New,Process,Report,Approve,Release,Posting,Prepare,Order,Request Approval,Print/Send,Navigate';

    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter("BWK Purchase Receipt")
        {
            action("NXT Purchase Receipt")
            {
                Caption = 'Purchase Receipt - NXT';
                Image = Report;
                Promoted = true;
                PromotedCategory = Category10;
                ApplicationArea = All;
                trigger OnAction()
                var
                    PurchReciptHeader: Record "Purch. Rcpt. Header";
                begin
                    PurchReciptHeader.Reset();
                    PurchReciptHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT Good Receipt Note", TRUE, TRUE, PurchReciptHeader);
                end;
            }
        }
        modify("BWK Purchase Receipt")
        {
            Visible = false;
        }

    }

    var
        myInt: Integer;
}