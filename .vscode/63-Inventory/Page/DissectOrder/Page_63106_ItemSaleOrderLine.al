page 63106 "NXT Item Sale Order Line"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Sales Line";
    Editable = false;
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("No."; Rec."No.")
                {

                }

                field(Description; Rec.Description)
                {

                }

                field("Description 2"; Rec."Description 2")
                {

                }

                field(Quantity; Rec.Quantity)
                {

                }
                field("Outstanding Quantity"; Rec."Outstanding Quantity")
                {

                }

            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }
}