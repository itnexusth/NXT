pageextension 60044 "NXT Goods Receipt Note Card" extends "BWK Goods Receipt Note Card"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter("BWK Purchase Order")
        {
            action("NXT Purchase Order")
            {
                Caption = 'Purchase Order - NXT';
                Image = PrintReport;
                ApplicationArea = all;
                trigger OnAction()
                var

                    PurchaseHeader: Record "Purchase Header";
                begin
                    PurchaseHeader.reset;
                    PurchaseHeader.SetRange("Document Type", Rec."Document Type");
                    PurchaseHeader.SetRange("No.", Rec."No.");
                    REPORT.RunModal(REPORT::"NXT PurchaseOrder", true, true, PurchaseHeader);
                end;
            }
            action("NXT Purchase Receipt")
            {
                Caption = 'Purchase Receipt - NXT';
                Image = Report;
                ApplicationArea = All;
                trigger OnAction()
                var
                    PurchReciptHeader: Record "Purch. Rcpt. Header";
                begin
                    PurchReciptHeader.Reset();
                    PurchReciptHeader.SetRange("No.", Rec."Last Receiving No.");
                    Report.Run(Report::"NXT Good Receipt Note", TRUE, TRUE, PurchReciptHeader);
                end;
            }
        }

        modify("BWK Purchase Order")
        {
            Visible = false;
        }
        modify("BWK Purchase Receipt")
        {
            Visible = false;
        }

        addafter("BWK Purchase Order_Promoted")
        {
            actionref("NXT Purchase Order_Promoted"; "NXT Purchase Order") { }
            actionref("NXT Purchase Receipt_Promoted"; "NXT Purchase Receipt") { }
        }
    }

    var
        myInt: Integer;
}