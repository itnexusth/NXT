pageextension 60004 "NXT Transfer Order" extends "Transfer Order"
{
    layout
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0239
        addafter(TransferLines)
        {

            group(Consignment)
            {

                field("NXT Transfer to Customer No."; Rec."NXT Transfer to Customer No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("NXT Customer Name"; Rec."NXT Customer Name")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Address"; Rec."NXT Customer Address")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Address 2"; Rec."NXT Customer Address 2")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer City"; Rec."NXT Customer City")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Post Code"; Rec."NXT Customer Post Code")
                {
                    ApplicationArea = All;
                }
                field("NXT Head Office"; Rec."NXT Head Office")
                {
                    ApplicationArea = All;
                }
                field("NXT Branch Code"; Rec."NXT Branch Code")
                {
                    ApplicationArea = All;
                }
            }
        }

        // Customize...Edit By TP as 05-11-2024 ASB2411-0063
        modify("Transfer-to Code")
        {
            trigger OnAfterValidate()
            var
                lLocation: Record Location;
            begin
                lLocation.Reset();
                lLocation.SetFilter(Code, '%1', Rec."Transfer-to Code");
                if lLocation.FindFirst() then begin
                    Rec.Validate("NXT Transfer to Customer No.", lLocation."NXT Sell-to Customer No.");
                    Rec.Modify();
                end;
            end;
        }
        // End Customize...Edit By TP as 05-11-2024 ASB2411-0063

    }

    actions
    {
        addafter("BWK Transfer Order")
        {
            action("NXT Delivery Note")
            {
                ApplicationArea = All;
                Caption = 'NXT Delivery Note';
                Promoted = true;
                PromotedCategory = Category8;
                PromotedIsBig = true;
                Image = PrintForm;

                trigger OnAction()
                var
                    TransferHeader: Record "Transfer Header";
                begin
                    TransferHeader.reset;
                    TransferHeader.SetFilter("No.", '%1', Rec."No.");
                    REPORT.RunModal(REPORT::"NXT Delivery Note", true, true, TransferHeader);
                end;
            }
        }
    }

    var
        myInt: Integer;
}