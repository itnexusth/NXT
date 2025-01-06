page 63101 "NXT Production Activities"
{
    Caption = 'Activities';
    PageType = CardPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Cue";

    layout
    {
        area(Content)
        {
            cuegroup("Assembly Order")
            {
                field("NXT Assembly Order"; Rec."NXT Assembly Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Assembly Orders";
                }
                field("NXT Posted Assembly Order"; Rec."NXT Posted Assembly Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Posted Assembly Orders";
                }
            }
            cuegroup("Tumbling")
            {
                field("NXT Tumbling Order"; Rec."NXT Tumbling Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Assembly Orders";
                }
                field("NXT Posted Tumbling Order"; Rec."NXT Posted Tumbling Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Posted Assembly Orders";
                }
            }
            cuegroup("Pork Cha-Shu")
            {
                field("NXT Pork Cha-Shu Order"; Rec."NXT Pork Cha-Shu Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Assembly Orders";
                }
                field("NXT Posted Pork Cha-Shu Order"; Rec."NXT Posted Pork Cha-Shu Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Posted Assembly Orders";
                }
            }
            cuegroup("Sauce and Soup")
            {
                field("NXT Sauce and Soup Order"; Rec."NXT Sauce and Soup Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Assembly Orders";
                }
                field("NXT Posted Sauce and Soup Order"; Rec."NXT Posted Sauce and Soup Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Posted Assembly Orders";
                }
            }
            cuegroup("Dissect Order")
            {
                field("NXT Dissect Order"; Rec."NXT Dissect Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "NXT Dissect Order List";
                }
                field("NXT Posted Dissect Order"; Rec."NXT Posted Dissect Order")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "NXT Posted Dissect Order List";
                }
            }
            cuegroup("Transfer Order")
            {
                field("NXT Transfer Order"; Rec."NXT Transfer Order")
                {
                    ApplicationArea = Suite;
                    DrillDownPageID = "Transfer Orders";
                }

                field("NXT Transfer Shipment"; Rec."NXT Transfer Shipment")
                {
                    ApplicationArea = Suite;
                    DrillDownPageID = "Posted Transfer Shipments";
                }

                field("NXT Transfer Receipt"; Rec."NXT Transfer Receipt")
                {
                    ApplicationArea = Suite;
                    DrillDownPageID = "Posted Transfer Receipts";
                }

            }

        }
    }

    actions
    {
        area(processing)
        {
            action("Set Up Cues")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Set Up Cues';
                Image = Setup;
                ToolTip = 'Set up the cues (status tiles) related to the role.';

                trigger OnAction()
                var
                    CueRecordRef: RecordRef;
                begin
                    CueRecordRef.GetTable(Rec);
                    CuesAndKpis.OpenCustomizePageForCurrentUser(CueRecordRef.Number);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset;
        if not Rec.Get then begin
            Rec.Init;
            Rec.Insert;
        end;

        // Rec.SetRespCenterFilter();
        // Rec.SetRange("Date Filter", 0D, WorkDate());
        // Rec.SetFilter("Date Filter2", '>=%1', WorkDate());
        // Rec.SetRange("User ID Filter", UserId());
        // Rec.SetFilter("Back Date Filter", '<%1', WorkDate);
    end;

    var
        CuesAndKpis: Codeunit "Cues And KPIs";
}