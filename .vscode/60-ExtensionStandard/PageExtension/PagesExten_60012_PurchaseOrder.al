pageextension 60012 "NXT Purchase Order" extends "Purchase Order"
{
    layout
    {
        // Add changes to page layout here
        addafter("BWK Cancel Remark")
        {
            //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
            field("NXT Shipping to Address"; Rec."NXT Shipping to Address")
            {
                ApplicationArea = All;
            }
            //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
        }
    }

    actions
    {
        // Add changes to page actions here
        addafter("BWK Purchase Order")
        {
            //Customize BW.WW LEK Wannarat ASB2412-0022 02-12-2024
            action("NXT Purchase Order")
            {
                Caption = 'NXT Purchase Order (TH)';
                Image = PrintReport;
                ApplicationArea = all;
                PromotedCategory = Category10;
                Promoted = true;
                PromotedIsBig = true;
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
            //Customize BW.WW LEK Wannarat ASB2412-0022 02-12-2024
            //Customize BW.WW LEK Wannarat ASB2412-0021 07-01-2025
            action("NXT Purchase Order Eng")
            {
                Caption = 'NXT Purchase Order (ENG)';
                Image = PrintReport;
                ApplicationArea = all;
                PromotedCategory = Category10;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                var

                    PurchaseHeader: Record "Purchase Header";
                begin
                    PurchaseHeader.reset;
                    PurchaseHeader.SetRange("Document Type", Rec."Document Type");
                    PurchaseHeader.SetRange("No.", Rec."No.");
                    REPORT.RunModal(REPORT::"NXT PurchaseOrder Eng", true, true, PurchaseHeader);
                end;
            }
            //Customize BW.WW LEK Wannarat ASB2412-0021 07-01-2025
        }

        //Customize By Mongkol.T WCB2503-0160
        modify("BWK Purchase Order")
        {
            Visible = false;
        }
        modify("BWK Purchase Order Eng")
        {
            Visible = false;
        }
        //Customize By Mongkol.T WCB2503-0160

    }

    var
        myInt: Integer;
}