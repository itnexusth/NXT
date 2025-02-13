page 65003 "NXT - HH Assembly Order List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "BWK HH Transaction Header";
    Caption = 'Hanheld - Assembly Order (Bigwork)';
    SourceTableView = where("BWK Document Type" = filter("Assembly Order"));
    DeleteAllowed = false;
    InsertAllowed = false;
    CardPageId = "NXT - HH Assembly Order Card";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("BWK No."; Rec."BWK No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Order No."; Rec."BWK Order No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Status"; Rec."BWK Status")
                {
                    ApplicationArea = All;
                }
                field("BWK Create By"; Rec."BWK Create By")
                {
                    ApplicationArea = All;
                }
                field("BWK Create Datetime"; Rec."BWK Create Datetime")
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
            action(AddNewDocument)
            {
                ApplicationArea = All;
                Caption = 'เพิ่มเอกสาร';
                Promoted = true;
                PromotedIsBig = true;
                Image = Add;
                ShortCutKey = 'F3';

                trigger OnAction()
                var
                    lrecHHTransactionHeader: Record "BWK HH Transaction Header";
                    lrecHHTransactionHeaderFind: Record "BWK HH Transaction Header";
                    lrecHandheldSetup: Record "BWK Handheld Setup";
                    NoSeriesMgt: Codeunit "No. Series";
                    lpageHHTransaction: page "NXT - HH Assembly Order Card";
                    lpageHHTransactionPhys: page "BWK HH Transaction Phys.";
                    UserSetup: Record "User Setup";
                // Options: Text;
                begin

                    // if Confirm('คุณต้องการเพิ่มเอกสารใช่หรือไม่?', false) then begin
                    //--------------------------------------------------
                    lrecHandheldSetup.Get();
                    lrecHandheldSetup.TestField("BWK HH Transaction Nos.");
                    //--------------------------------------------------

                    lrecHHTransactionHeader.Init();
                    lrecHHTransactionHeader."BWK Document Type" := lrecHHTransactionHeader."BWK Document Type"::"Assembly Order";
                    lrecHHTransactionHeader."BWK No." := NoSeriesMgt.GetNextNo(lrecHandheldSetup."BWK HH Transaction Nos.", WorkDate, true);
                    lrecHHTransactionHeader."BWK No. Series" := lrecHandheldSetup."BWK HH Transaction Nos.";

                    lrecHHTransactionHeader.Insert(True);

                    Clear(lpageHHTransaction);
                    lrecHHTransactionHeaderFind.Reset();
                    lrecHHTransactionHeaderFind.SetFilter("BWK Document Type", '%1', lrecHHTransactionHeaderFind."BWK Document Type"::"Assembly Order");
                    lrecHHTransactionHeaderFind.SetFilter("BWK No.", '%1', lrecHHTransactionHeader."BWK No.");
                    If lrecHHTransactionHeaderFind.Find('-') then begin
                        lpageHHTransaction.SetTableView(lrecHHTransactionHeaderFind);
                        lpageHHTransaction.Run();
                    end;
                end;

                //  end;

            }
        }
    }
}