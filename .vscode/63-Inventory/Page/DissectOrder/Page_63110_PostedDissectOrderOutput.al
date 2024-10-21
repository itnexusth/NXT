page 63110 "NXT Posted Dissect Order Out."
{
    AutoSplitKey = true;
    Caption = 'Lines';
    DelayedInsert = true;
    LinksAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    MultipleNewLines = true;
    PageType = ListPart;
    SourceTable = "Item Ledger Entry";
    SourceTableView = where("Entry Type" = filter("Positive Adjmt."));

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field("BWK Descriptin 2"; Rec."BWK Descriptin 2")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                // field("BWK Bin Code"; Rec."BWK Bin Code")
                // {
                //     ApplicationArea = All;
                //     Editable = false;
                // }
                field("Lot No."; Rec."Lot No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("NXT Yield %"; Rec."NXT Yield %")
                {
                    ApplicationArea = All;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
                field("NXT Base Unit of Measure"; Rec."NXT Base Unit of Measure")
                {
                    ApplicationArea = All;
                }

                field("Unit Cost"; GDecUnitCost)
                {
                    ApplicationArea = All;
                }
                field(Amount; Rec."Cost Amount (Actual)")
                {
                    ApplicationArea = All;
                }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            group("&Line")
            {
                Caption = '&Line';
                Image = Line;

            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        GDecUnitCost := 0;

        Rec.CalcFields("Cost Amount (Actual)");

        If Rec.Quantity <> 0 then
            GDecUnitCost := Round(rec."Cost Amount (Actual)" / rec.Quantity, 0.00001)

    end;

    var
        GDecUnitCost: Decimal;
}