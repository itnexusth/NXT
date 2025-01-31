pageextension 60035 "NXT_Customer List" extends "Customer List"
{
    layout
    {
        addafter("Name 2")
        {
            field("NXT_Search Name"; Rec."Search Name")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
        addafter("Return Orders")
        {
            action(NXT_UpdateSearchName)
            {
                ApplicationArea = All;
                Image = UpdateDescription;
                Caption = 'Update Search Name - NXT';
                trigger OnAction()
                var
                    Customer: Record Customer;
                begin
                    Customer.Reset();
                    Customer.SetFilter("NXT_Search Name", '%1', '');
                    if Customer.FindFirst() then begin
                        repeat
                            Customer."NXT_Search Name" := Customer."Search Name";
                            Customer.Modify();
                        until Customer.Next = 0;
                    end;
                end;
            }
        }
        addafter("Return Orders_Promoted")
        {
            actionref(NXT_UpdateSearchName_promoted; NXT_UpdateSearchName)
            { }
        }
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
    }

    var
        myInt: Integer;
}