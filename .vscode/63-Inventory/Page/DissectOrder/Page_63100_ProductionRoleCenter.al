page 63100 "NXT Production Role Center"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            part(NXTProductionActivities; "NXT Production Activities")
            {
                ApplicationArea = Basic, Suite;
            }
        }
    }

    actions
    {
        area(Sections)
        {

            group("Purchase")
            {
                action("Purchase Requisition")
                {
                    ApplicationArea = All;
                    Caption = 'Purchase Requisition';
                    Image = List;
                    RunObject = page "BWK Purchase Requisition List";
                }
            }

            group("Production Order")
            {
                action("Dissect Order")
                {
                    ApplicationArea = All;
                    Image = List;
                    RunObject = page "NXT Dissect Order List";
                }

                action("Posted Dissect Order")
                {
                    ApplicationArea = All;
                    Image = List;
                    RunObject = page "NXT Posted Dissect Order List";
                }

                action("Assembly Order")
                {
                    ApplicationArea = All;
                    Image = AssemblyOrder;
                    RunObject = page "Assembly Orders";
                }


            }

            group("Production History")
            {
                Caption = 'History';

                action("Posted Assembly Orders")
                {
                    ApplicationArea = All;
                    Image = AssemblyOrder;
                    RunObject = page "Posted Assembly Orders";
                }
            }


            group("Production Setup")
            {
                Caption = 'Setup';

                action("Item")
                {
                    ApplicationArea = All;
                    Caption = 'Item';
                    Image = Vendor;
                    RunObject = page "Item List";
                }

                action("Inventory Setup")
                {
                    ApplicationArea = All;
                    Caption = 'Inventory Setup';
                    Image = Vendor;
                    RunObject = page "Inventory Setup";
                }

            }


            group("Production Report")
            {
                Caption = 'Report';

                group("BWK Report Not Show Cost")
                {
                    Caption = 'Not Show Cost';
                    action("BWK Stock Movement")
                    {
                        Caption = 'Stock Movement';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock Movement";
                    }
                    action("BWK Stock On Hand")
                    {
                        Caption = 'Stock On Hand';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock On Hand";
                    }

                    action("BWK Stock On Hand By Bin")
                    {
                        Caption = 'Stock On Hand By Bin';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock On Hand By Bin";
                    }

                    action("BWK Stock Non Movement")
                    {
                        Caption = 'Stock Non Movement';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock Non Movement";
                    }

                }

                group("BWK Report Show Cost")
                {
                    Caption = 'Show Cost';
                    action("Inventory Valuation")
                    {
                        Caption = 'Inventory Valuation';
                        ApplicationArea = all;
                        RunObject = report "Inventory Valuation";
                    }

                    action("BWK Stock Card Cost")
                    {
                        Caption = 'Stock Card Cost';
                        ApplicationArea = all;
                        RunObject = report "BWK Report Stock Card Cost";
                    }

                }
            }
        }
    }

    var
        myInt: Integer;
}