pageextension 60022 "NXT Assembly Order" extends "Assembly Order"
{
    layout
    {

        modify("Item No.")
        {
            trigger OnAfterValidate()
            var
                Selected: Integer;
                Litem: Record Item;
            begin
                //PT --13022025 -- ASB2502-0172
                Litem.Reset();
                Litem.SetFilter("No.", '%1', Rec."Item No.");
                if Litem.FindFirst() then begin
                    if Litem."NXT Assembly Order Type" = Litem."NXT Assembly Order Type"::" " then begin
                        Rec.Validate("NXT Production Type", Rec."NXT Production Type"::Assembly);
                        Rec.Modify();
                    end else begin
                        Rec.Validate("NXT Production Type", Litem."NXT Assembly Order Type");
                        Rec.Modify();
                    end;
                end;
                //PT --13022025 -- ASB2502-0172

                // //Customize BW.WW LEK Wannarat 19-12-2024 
                if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then begin
                    if Litem.Get(Rec."Item No.") then begin
                        Rec."NXT Tumb. Packing Yield(%)" := Litem."NXT Yield % Item Card";
                        if Rec."NXT Tumb. Packing Yield(%)" <> 0 then
                            Rec."NXT Tumb. Cost After Yield per Pack" := Rec."NXT Tumb. Cost per Pack" / Rec."NXT Tumb. Packing Yield(%)";
                    end;
                end;
                if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
                    if Rec."NXT Pork Material Total Weight" <> 0 then
                        Rec.Validate("NXT Pork Material Cost/kg", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Material Total Weight");
                    if Rec."NXT Pork Material Total Weight" <> 0 then
                        Rec.Validate("NXT Pork Yield Before Packing(%)", Rec."NXT Pork Weight Before Packing(Kg)" / Rec."NXT Pork Material Total Weight");
                    if Rec."NXT Pork Weight Before Packing(Kg)" <> 0 then
                        Rec.Validate("NXT Pork Cost Before Packing", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Weight Before Packing(Kg)");
                end;

                CurrPage.Update(true);

                // end;
                //Customize BW.WW LEK Wannarat 19-12-2024 
            end;
        }
        addafter("No.")
        {
            field("NXT Production Type"; Rec."NXT Production Type")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = false;

                trigger OnValidate()
                var
                    AssemblyLine: Record "Assembly Line";
                begin
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                    if Rec."NXT Production Type" <> xRec."NXT Production Type" then begin
                        AssemblyLine.Reset();
                        AssemblyLine.SetFilter("Document Type", '%1', Rec."Document Type");
                        AssemblyLine.SetFilter("Document No.", '%1', Rec."No.");
                        if AssemblyLine.FindFirst() then begin
                            repeat
                                AssemblyLine.Validate("NXT Production Type", Rec."NXT Production Type");
                                AssemblyLine.Modify();
                            until AssemblyLine.Next = 0;
                            // AssemblyLine.ModifyAll("NXT Production Type", Rec."NXT Production Type", true);
                        end;
                        CurrPage.Update(true);
                        CurrPage.SaveRecord();
                    end;
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                end;
            }

        }
        addafter(Control2)
        {
            group("Pork Cha-Shu")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                group("Total Material RM")
                {
                    field("NXT RM Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT RM Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT RM Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total Material Beef")
                {
                    field("NXT Beef Total Material Weight(Kg)"; Rec."NXT Beef Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Beef Material Cost(B/kg)"; Rec."NXT Beef Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Beef Total Material Cost"; Rec."NXT Beef Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Total After Weight Cut/Trim"; Rec."NXT Total after Weight Cut/Trim")
                    {
                        ApplicationArea = all;
                    }
                }
                group("Before")
                {
                    field("NXT Pork Material Cost Total Amt."; Rec."NXT Pork Material Cost Total Amt.")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Material Total Weight"; Rec."NXT Pork Material Total Weight")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Material Cost/Kg"; Rec."NXT Pork Material Cost/Kg")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Weight After Packing Kg"; Rec."NXT Pork Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        ShowMandatory = true;
                        StyleExpr = StytesPork;
                    }
                    field("NXT Pork Weight Before Packing(Pack)"; Rec."NXT Pork Weight Before Packing(Pack)")
                    {
                        ApplicationArea = All;
                    }

                    field("NXT Pork Yield Before Packing(%)"; Rec."NXT Pork Yield Before Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Cost Before Packing"; Rec."NXT Pork Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group(After)
                {
                    field("NXT Pork Finish Goods After Packing(Pack)"; Rec."NXT Pork Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        ShowMandatory = true;
                        StyleExpr = StytesPork;
                    }
                    field("NXT Pork Finish Goods After Packing(Kg)"; Rec."NXT Pork Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Finish Goods Yield After Packing(%)"; Rec."NXT Pork Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Cost After Packing"; Rec."NXT Pork Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Packing Cost")
                {
                    field("NXT Pork Total Packing(B/kg)"; Rec."NXT Pork Total Packing(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Total Cost(B/kg)"; Rec."NXT Pork Total Cost(B/kg)")
                    {
                        ApplicationArea = all;
                    }
                }
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
            }
            group("Sauce soup")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                group("Total Material")
                {
                    field("NXT Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total After Boiling")
                {
                    field("NXT Soup Weight After Boiling(Kg)"; Rec."NXT Soup Weight After Boiling(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }

                    field("NXT Soup Yield After Boiling(%)"; Rec."NXT Soup Yield After Boiling(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost After Boiling(B/Kg)"; Rec."NXT Soup Cost After Boiling(B/Kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total After Packing")
                {
                    field("NXT Soup Total Weight Before Packing(Kg)"; Rec."NXT Soup Total Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }
                    field("NXT Soup Total Weight Before Packing(Pack)"; Rec."NXT Soup Total Weight Before Packing(Pack)")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Soup Yield Before Packing(%)"; Rec."NXT Soup Yield Before Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost Before Packing"; Rec."NXT Soup Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group(Pack)
                {
                    field("NXT Soup Amount Per Pack(Kg)"; Rec."NXT Soup Amount Per Pack(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        // ShowMandatory = true;
                        Editable = false;
                    }
                    field("NXT Soup Finish Goods After Packing(Pack)"; Rec."NXT Soup Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }
                    field("NXT Soup Finish Goods After Packing(Kg)"; Rec."NXT Soup Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Average Weight par Pack"; Rec."NXT Soup Average Weight par Pack")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Finish Goods Yield After Packing(%)"; Rec."NXT Soup Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost After Packing"; Rec."NXT Soup Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }

                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
            }
            group("Tumbling")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                group("Tumb. Total Material")
                {
                    Caption = 'Total Material';
                    field("NXT Tumb. Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Tumb. Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. Before")
                {
                    Caption = 'Before';
                    field("NXT Tumb. Total Weight Before Packing(Kg)"; Rec."NXT Tumb. Total Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesTumbling;
                        ShowMandatory = true;
                    }
                    field("NXT Tumb. Total Weight Before Packing(Pack)"; Rec."NXT Tumb. Total Weight Before Packing(Pack)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost Before Packing"; Rec."NXT Tumb. Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. After")
                {
                    Caption = 'After';
                    field("NXT Tumb. Finish Goods After Packing(Pack)"; Rec."NXT Tumb. Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesTumbling;
                        ShowMandatory = true;
                    }
                    field("NXT Tumb. Finish Goods After Packing(Kg)"; Rec."NXT Tumb. Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Finish Goods Yield After Packing(%)"; Rec."NXT Tumb. Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost After Packing"; Rec."NXT Tumb. Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. Packing Cost")
                {
                    Caption = 'Packing Cost';
                    field("NXT Tumb. Cost Finished(B/kg)"; Rec."NXT Tumb. Cost Finished(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Packing(B/kg)"; Rec."NXT Tumb. Total Packing(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Cost(B/kg)"; Rec."NXT Tumb. Total Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Finish Product / Pack")
                {
                    field("NXT Tumb. Cost per Pack"; Rec."NXT Tumb. Cost per Pack")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Packing Yield(%)"; Rec."NXT Tumb. Packing Yield(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost After Yield per Pack"; Rec."NXT Tumb. Cost After Yield per Pack")
                    {
                        ApplicationArea = All;
                    }
                }
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
            }
        }
    }
    actions
    {

        modify("Re&lease")
        {
            trigger OnBeforeAction()
            var
                myInt: Integer;
            begin
                if not ((Rec."NXT Production Type" = Rec."NXT Production Type"::" ") or (Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly)) then
                    Rec.TestField("NXT Re Cal. QTY Assemblys", true);
            end;
        }
        modify("P&ost")
        {
            trigger OnBeforeAction()
            var
                myInt: Integer;
            begin
                if not ((Rec."NXT Production Type" = Rec."NXT Production Type"::" ") or (Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly)) then
                    Rec.TestField("NXT Re Cal. QTY Assemblys", true);
            end;
        }
        modify("Post &Batch")
        {
            trigger OnBeforeAction()
            var
                myInt: Integer;
            begin
                if not ((Rec."NXT Production Type" = Rec."NXT Production Type"::" ") or (Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly)) then
                    Rec.TestField("NXT Re Cal. QTY Assemblys", true);
            end;
        }

        addafter(CreateItemReclass)
        {
            // action("NXT Re Cal. QTY Assembly")
            // {
            //     ApplicationArea = all;
            //     Visible = not ((Rec."NXT Production Type" = Rec."NXT Production Type"::" ") or (Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly));
            //     trigger OnAction()
            //     var
            //         AssemOrderLine: Record "Assembly Line";
            //         AssemLineSumAll: Record "Assembly Line";
            //         AssemLineSumItem: Record "Assembly Line";
            //         AssemLineCalPorkBeef: Record "Assembly Line";
            //         AssemLineCalPorkRM: Record "Assembly Line";
            //         AssemLineCalRM: Record "Assembly Line";
            //         AssemLineCalTumb: Record "Assembly Line";
            //         AssemOrderHeader: Record "Assembly Header";
            //         Litem: Record Item;
            //         QtyFG: Decimal;
            //         Reservation: Record "Reservation Entry";
            //         itemtracking: Record "Item Tracking Code";
            //         unitofmeasure: Record "Unit of Measure";
            //         Itemunitofmeasure: Record "Item Unit of Measure";
            //         BaseItemunitofmeasure: Record "Item Unit of Measure";
            //         LitemBaseunit: Record Item;
            //         ValueFieldConvert: Record "Unit of Measure";
            //         ItemValueFieldConvert: Record "Item Unit of Measure";
            //         checkpack: Boolean;
            //     begin
            //         //Customize BW.WW LEK Wannarat 19-12-2024 
            //         checkpack := false;
            //         AssemOrderLine.Reset();
            //         AssemOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
            //         AssemOrderLine.SetFilter("Document No.", '%1', Rec."No.");
            //         AssemOrderLine.SetFilter(Type, '%1', AssemOrderLine.Type::Item);
            //         if AssemOrderLine.FindFirst() then begin
            //             repeat
            //                 Litem.Reset();
            //                 Litem.SetFilter("No.", '%1', AssemOrderLine."No.");
            //                 Litem.SetFilter("Item Tracking Code", '<>%1', '');
            //                 if Litem.FindFirst() then begin
            //                     itemtracking.Reset();
            //                     itemtracking.SetFilter(Code, '%1', Litem."Item Tracking Code");
            //                     if itemtracking.FindFirst() then begin
            //                         if ((itemtracking."Lot Specific Tracking") or (itemtracking."SN Specific Tracking")) then begin
            //                             Reservation.Reset();
            //                             Reservation.SetFilter("Source Type", '%1', 901);
            //                             Reservation.SetFilter("Source Subtype", '%1', 1);
            //                             Reservation.SetFilter("Source ID", '%1', AssemOrderLine."Document No.");
            //                             Reservation.SetFilter("Source Ref. No.", '%1', AssemOrderLine."Line No.");
            //                             if not Reservation.FindFirst() then begin
            //                                 Reservation.CalcSums(Quantity);
            //                                 if abs(AssemOrderLine.Quantity) <> abs(Reservation.Quantity) then
            //                                     Error('Can not Re Cal. because Item %1 Line No. %2 Item Tracking Line is incomplete!!', AssemOrderLine."No.", AssemOrderLine."Line No.");
            //                             end;
            //                         end;
            //                     end;
            //                 end;
            //             until AssemOrderLine.Next = 0;
            //         end;


            //         case Rec."NXT Production Type" of
            //             Rec."NXT Production Type"::"Sauce and Soup":
            //                 begin

            //                     Rec.TestField("NXT Soup Weight After Boiling(Kg)");
            //                     Rec.TestField("NXT Soup Total Weight Before Packing(Kg)");
            //                     Rec.TestField("NXT Soup Amount Per Pack(Kg)");
            //                     Rec.TestField("NXT Soup Finish Goods After Packing(Pack)");

            //                     // AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Cost", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Average Weight par Pack", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Cost After Packing", 0);
            //                     // AssemOrderHeader.Validate("NXT Material Cost(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Yield After Boiling(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Cost After Boiling(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Yield Before Packing(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Cost Before Packing", 0);
            //                     // AssemOrderHeader.Validate("NXT Soup Finish Goods Yield After Packing(%)", 0);

            //                     AssemOrderHeader.Reset();
            //                     AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                     if AssemOrderHeader.FindFirst() then begin

            //                         LitemBaseunit.Reset();
            //                         LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                         if LitemBaseunit.FindFirst() then begin
            //                             if LitemBaseunit."Base Unit of Measure" = 'PK' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert KG", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then begin
            //                                                             AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                         end;
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert KG", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then begin
            //                                                         AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                     end;
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end else if LitemBaseunit."Base Unit of Measure" = 'KG' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert Pack", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then begin
            //                                                             AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                         end;
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then
            //                                                         AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end;
            //                         end;

            //                         unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
            //                         if unitofmeasure."NXT Convert Pack" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
            //                             QtyFG := AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)";
            //                         end;
            //                         if unitofmeasure."NXT Convert KG" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Soup Finish Goods After Packing(Kg)");
            //                             QtyFG := AssemOrderHeader."NXT Soup Finish Goods After Packing(Kg)";
            //                         end;
            //                         AssemOrderHeader.Modify;
            //                     end;

            //                     AssemLineSumAll.Reset();
            //                     AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
            //                     AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
            //                     if AssemLineSumAll.FindFirst() then begin
            //                         repeat
            //                             if QtyFG <> 0 then begin
            //                                 AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
            //                                 AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
            //                             end;
            //                             AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
            //                             AssemLineSumAll.Modify;
            //                         until AssemLineSumAll.Next = 0;
            //                     end;

            //                     AssemLineSumAll.Reset();
            //                     AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
            //                     AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
            //                     if AssemLineSumAll.FindFirst() then begin
            //                         AssemLineSumAll.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost");

            //                         AssemOrderHeader.Reset();
            //                         AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                         if AssemOrderHeader.FindFirst() then begin
            //                             AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineSumAll."NXT Material Weight(Kg)");
            //                             AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineSumAll."NXT Material Cost");
            //                             if AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Average Weight par Pack", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
            //                             if AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Cost After Packing", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
            //                             if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
            //                             if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Yield After Boiling(%)", (AssemOrderHeader."NXT Soup Weight After Boiling(Kg)" / AssemOrderHeader."NXT Total Material Weight(Kg)") * 100);
            //                             if AssemOrderHeader."NXT Soup Yield After Boiling(%)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Cost After Boiling(B/kg)", (AssemOrderHeader."NXT Material Cost(B/kg)" / AssemOrderHeader."NXT Soup Yield After Boiling(%)") * 100);
            //                             if AssemOrderHeader."NXT Soup Weight After Boiling(Kg)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Yield Before Packing(%)", (AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / AssemOrderHeader."NXT Soup Weight After Boiling(Kg)") * 100);
            //                             if AssemOrderHeader."NXT Soup Yield Before Packing(%)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Cost Before Packing", (AssemOrderHeader."NXT Soup Cost After Boiling(B/kg)" / AssemOrderHeader."NXT Soup Yield Before Packing(%)") * 100);

            //                             if AssemOrderHeader."NXT Soup Total Weight Before Packing(Pack)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Soup Finish Goods Yield After Packing(%)", ((AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Soup Total Weight Before Packing(Pack)") * 100));

            //                             AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
            //                             AssemOrderHeader.Modify;
            //                         end;
            //                     end;
            //                 end;
            //             // end;
            //             Rec."NXT Production Type"::"Pork Cha-Shu":
            //                 begin
            //                     Itemunitofmeasure.Reset();
            //                     Itemunitofmeasure.SetFilter("Item No.", '%1', Rec."Item No.");
            //                     Itemunitofmeasure.SetFilter(Code, '%1', 'KG');
            //                     if Itemunitofmeasure.FindFirst() then begin
            //                         Rec.TestField("NXT Pork Weight Before Packing(Kg)");
            //                     end;

            //                     // AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Pack)", 0);
            //                     // AssemOrderHeader.Validate("NXT Beef Total Material Weight(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Beef Material Cost(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Beef Total Material Cost", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Cost", 0);
            //                     // AssemOrderHeader.Validate("NXT Material Cost(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Total Packing(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Material Cost Total Amt.", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Material Total Weight", 0);
            //                     // AssemOrderHeader.Validate("NXT Total After Weight Cut/Trim", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Material Cost/kg", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Cost Before Packing", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Material Cost/kg", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Yield Before Packing(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Total Cost(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Finish Goods Yield After Packing(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Pork Cost After Packing", 0);

            //                     AssemOrderHeader.Reset();
            //                     AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                     if AssemOrderHeader.FindFirst() then begin

            //                         LitemBaseunit.Reset();
            //                         LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                         if LitemBaseunit.FindFirst() then begin
            //                             if LitemBaseunit."Base Unit of Measure" = 'PK' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert KG", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then
            //                                                             AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert KG", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then
            //                                                         AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end else if LitemBaseunit."Base Unit of Measure" = 'KG' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert Pack", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then
            //                                                             AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then
            //                                                         AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end;
            //                         end;

            //                         unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
            //                         if unitofmeasure."NXT Convert Pack" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)");
            //                             QtyFG := AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)";
            //                         end else if unitofmeasure."NXT Convert KG" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)");
            //                             QtyFG := AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)";
            //                         end;
            //                         AssemOrderHeader.Modify;
            //                     end;

            //                     AssemLineSumAll.Reset();
            //                     AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
            //                     AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
            //                     if AssemLineSumAll.FindFirst() then begin
            //                         repeat
            //                             if QtyFG <> 0 then begin
            //                                 AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
            //                                 AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
            //                             end;
            //                             AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
            //                             AssemLineSumAll.Modify;
            //                         until AssemLineSumAll.Next = 0;
            //                     end;

            //                     AssemOrderHeader.Reset();
            //                     AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                     if AssemOrderHeader.FindFirst() then begin
            //                         AssemLineCalPorkBeef.Reset();
            //                         AssemLineCalPorkBeef.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemLineCalPorkBeef.SetFilter("Document No.", '%1', Rec."No.");
            //                         AssemLineCalPorkBeef.SetFilter(Type, '%1', AssemLineCalPorkBeef.Type::Item);
            //                         AssemLineCalPorkBeef.SetFilter("NXT Pork RM Meat", '%1', true);
            //                         if AssemLineCalPorkBeef.FindFirst() then begin
            //                             AssemLineCalPorkBeef.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost", "NXT Pork Weight After Cut/Trim", "Unit Cost");
            //                             AssemOrderHeader.Validate("NXT Beef Total Material Weight(Kg)", AssemLineCalPorkBeef."NXT Material Weight(Kg)");
            //                             AssemOrderHeader.Validate("NXT Beef Material Cost(B/kg)", AssemLineCalPorkBeef."Unit Cost");
            //                             AssemOrderHeader.Validate("NXT Beef Total Material Cost", AssemLineCalPorkBeef."NXT Material Cost");
            //                         end;

            //                         AssemLineCalPorkRM.Reset();
            //                         AssemLineCalPorkRM.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemLineCalPorkRM.SetFilter("Document No.", '%1', Rec."No.");
            //                         AssemLineCalPorkRM.SetFilter(Type, '%1', AssemLineCalPorkRM.Type::Item);
            //                         AssemLineCalPorkRM.SetFilter("NXT Pork RM Meat", '%1', false);
            //                         if AssemLineCalPorkRM.FindFirst() then begin
            //                             AssemLineCalPorkRM.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost");
            //                             AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineCalPorkRM."NXT Material Weight(Kg)");
            //                             AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineCalPorkRM."NXT Material Cost");
            //                             if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
            //                         end;

            //                         AssemLineCalRM.Reset();
            //                         AssemLineCalRM.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemLineCalRM.SetFilter("Document No.", '%1', Rec."No.");
            //                         AssemLineCalRM.SetFilter(Type, '%1', AssemLineCalRM.Type::Resource);
            //                         if AssemLineCalRM.FindFirst() then begin
            //                             AssemLineCalRM.CalcSums("Unit Cost");
            //                             AssemOrderHeader.Validate("NXT Pork Total Packing(B/kg)", AssemLineCalRM."Unit Cost");
            //                         end;


            //                         AssemOrderHeader.Validate("NXT Pork Material Cost Total Amt.", AssemOrderHeader."NXT Beef Total Material Cost" + AssemOrderHeader."NXT Total Material Cost");
            //                         AssemOrderHeader.Validate("NXT Pork Material Total Weight", AssemOrderHeader."NXT Total Material Weight(Kg)" + AssemLineCalPorkBeef."NXT Pork Weight After Cut/Trim");
            //                         AssemOrderHeader.Validate("NXT Total After Weight Cut/Trim", AssemLineCalPorkBeef."NXT Pork Weight After Cut/Trim");
            //                         if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Material Cost/kg", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Material Total Weight");
            //                         if AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Cost Before Packing", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Weight Before Packing(Kg)");
            //                         if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Material Cost/kg", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Material Total Weight");
            //                         if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Yield Before Packing(%)", (AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" / AssemOrderHeader."NXT Pork Material Total Weight") * 100);
            //                         AssemOrderHeader.Validate("NXT Pork Total Cost(B/kg)", AssemOrderHeader."NXT Pork Cost Before Packing" + AssemOrderHeader."NXT Pork Total Packing(B/kg)");
            //                         if AssemOrderHeader."NXT Pork Weight Before Packing(Pack)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Finish Goods Yield After Packing(%)", (AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Pork Weight Before Packing(Pack)") * 100);

            //                         if AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Pork Cost After Packing", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)");
            //                         AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
            //                         AssemOrderHeader.Modify;
            //                     end;

            //                     // end;
            //                 end;
            //             Rec."NXT Production Type"::Tumbling:
            //                 begin
            //                     Itemunitofmeasure.Reset();
            //                     Itemunitofmeasure.SetFilter("Item No.", '%1', Rec."Item No.");
            //                     Itemunitofmeasure.SetFilter(Code, '%1', 'PK');
            //                     if Itemunitofmeasure.FindFirst() then begin
            //                         Rec.TestField("NXT Tumb. Finish Goods After Packing(Pack)");
            //                         checkpack := true;
            //                     end;

            //                     // AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Total Material Cost", 0);
            //                     // AssemOrderHeader.Validate("NXT Material Cost(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Cost Finished(B/kg)", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Cost After Yield per Pack", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Packing Yield(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Cost Before Packing", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Finish Goods Yield After Packing(%)", 0);
            //                     // AssemOrderHeader.Validate("NXT Tumb. Cost After Packing", 0);


            //                     AssemOrderHeader.Reset();
            //                     AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                     if AssemOrderHeader.FindFirst() then begin

            //                         LitemBaseunit.Reset();
            //                         LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                         if LitemBaseunit.FindFirst() then begin
            //                             if LitemBaseunit."Base Unit of Measure" = 'PK' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert KG", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then
            //                                                             AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert KG", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end else if LitemBaseunit."Base Unit of Measure" = 'KG' then begin
            //                                 BaseItemunitofmeasure.Reset();
            //                                 BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                 BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                 if BaseItemunitofmeasure.FindFirst() then begin
            //                                     unitofmeasure.Reset();
            //                                     unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                     if unitofmeasure.FindFirst() then begin
            //                                         Itemunitofmeasure.Reset();
            //                                         Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                         Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                         if Itemunitofmeasure.FindFirst() then begin

            //                                             //Field KG to PACK
            //                                             ValueFieldConvert.Reset();
            //                                             ValueFieldConvert.SetFilter("NXT Convert Pack", '%1', true);
            //                                             if ValueFieldConvert.FindFirst() then begin
            //                                                 ItemValueFieldConvert.Reset();
            //                                                 ItemValueFieldConvert.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                                 ItemValueFieldConvert.SetFilter(Code, '%1', ValueFieldConvert.Code);
            //                                                 if ItemValueFieldConvert.FindFirst() then begin
            //                                                     if BaseItemunitofmeasure."Qty. per Unit of Measure" < ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         if ItemValueFieldConvert."Qty. per Unit of Measure" <> 0 then
            //                                                             AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" / ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" * ItemValueFieldConvert."Qty. per Unit of Measure");
            //                                                     end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = ItemValueFieldConvert."Qty. per Unit of Measure" then begin
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)");
            //                                                     end;
            //                                                 end;
            //                                             end;
            //                                             //Field KG to PACK
            //                                         end;
            //                                     end;
            //                                 end;

            //                                 LitemBaseunit.Reset();
            //                                 LitemBaseunit.SetFilter("No.", '%1', AssemOrderHeader."Item No.");
            //                                 if LitemBaseunit.FindFirst() then begin
            //                                     BaseItemunitofmeasure.Reset();
            //                                     BaseItemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                     BaseItemunitofmeasure.SetFilter(Code, '%1', LitemBaseunit."Base Unit of Measure");
            //                                     if BaseItemunitofmeasure.FindFirst() then begin
            //                                         unitofmeasure.Reset();
            //                                         unitofmeasure.SetFilter("NXT Convert Pack", '%1', true);
            //                                         if unitofmeasure.FindFirst() then begin
            //                                             Itemunitofmeasure.Reset();
            //                                             Itemunitofmeasure.SetFilter("Item No.", '%1', AssemOrderHeader."Item No.");
            //                                             Itemunitofmeasure.SetFilter(Code, '%1', unitofmeasure.Code);
            //                                             if Itemunitofmeasure.FindFirst() then begin
            //                                                 if BaseItemunitofmeasure."Qty. per Unit of Measure" < Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" > Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     if Itemunitofmeasure."Qty. per Unit of Measure" <> 0 then
            //                                                         AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" / Itemunitofmeasure."Qty. per Unit of Measure");
            //                                                 end else if BaseItemunitofmeasure."Qty. per Unit of Measure" = Itemunitofmeasure."Qty. per Unit of Measure" then begin
            //                                                     AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)");
            //                                                 end;
            //                                             end;
            //                                         end;
            //                                     end;
            //                                 end;
            //                             end;
            //                         end;

            //                         unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
            //                         if unitofmeasure."NXT Convert Pack" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)");
            //                             QtyFG := AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)";
            //                         end else if unitofmeasure."NXT Convert KG" then begin
            //                             // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)");
            //                             QtyFG := AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)";
            //                         end;
            //                         AssemOrderHeader.Modify;
            //                     end;

            //                     AssemLineSumAll.Reset();
            //                     AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
            //                     AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
            //                     if AssemLineSumAll.FindFirst() then begin
            //                         repeat
            //                             if QtyFG <> 0 then begin
            //                                 AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
            //                                 AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
            //                             end;
            //                             AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
            //                             AssemLineSumAll.Modify;
            //                         until AssemLineSumAll.Next = 0;
            //                     end;

            //                     AssemOrderHeader.Reset();
            //                     AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
            //                     AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
            //                     if AssemOrderHeader.FindFirst() then begin
            //                         AssemLineCalPorkRM.Reset();
            //                         AssemLineCalPorkRM.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemLineCalPorkRM.SetFilter("Document No.", '%1', Rec."No.");
            //                         AssemLineCalPorkRM.SetFilter(Type, '%1', AssemLineCalPorkRM.Type::Item);
            //                         if AssemLineCalPorkRM.FindFirst() then begin
            //                             AssemLineCalPorkRM.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost", "NXT Tumb. Cutting Wt.");

            //                             AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineCalPorkRM."NXT Material Weight(Kg)");
            //                             AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineCalPorkRM."NXT Material Cost");
            //                             if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
            //                             if AssemLineCalPorkRM."NXT Tumb. Cutting Wt." <> 0 then
            //                                 AssemOrderHeader.Validate("NXT Tumb. Cost Finished(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemLineCalPorkRM."NXT Tumb. Cutting Wt.");
            //                         end;

            //                         AssemLineCalRM.Reset();
            //                         AssemLineCalRM.SetFilter("Document Type", '%1', Rec."Document Type");
            //                         AssemLineCalRM.SetFilter("Document No.", '%1', Rec."No.");
            //                         AssemLineCalRM.SetFilter(Type, '%1', AssemLineCalRM.Type::Resource);
            //                         if AssemLineCalRM.FindFirst() then begin
            //                             AssemLineCalRM.CalcSums("Unit Cost");
            //                             AssemOrderHeader.Validate("NXT Tumb. Total Packing(B/kg)", AssemLineCalRM."Unit Cost");
            //                             AssemOrderHeader.Validate("NXT Tumb. Total Cost(B/kg)", AssemOrderHeader."NXT Tumb. Cost Finished(B/kg)" + AssemOrderHeader."NXT Tumb. Total Packing(B/kg)");
            //                             AssemOrderHeader.Validate("NXT Tumb. Cost per Pack", AssemOrderHeader."NXT Tumb. Total Cost(B/kg)" / 2);
            //                             Litem.Reset();
            //                             if Litem.Get(AssemOrderHeader."Item No.") then begin
            //                                 Litem.TestField("NXT Yield % Item Card");
            //                                 AssemOrderHeader.Validate("NXT Tumb. Packing Yield(%)", Litem."NXT Yield % Item Card");
            //                                 if AssemOrderHeader."NXT Tumb. Packing Yield(%)" <> 0 then
            //                                     AssemOrderHeader.Validate("NXT Tumb. Cost After Yield per Pack", (AssemOrderHeader."NXT Tumb. Cost per Pack" / AssemOrderHeader."NXT Tumb. Packing Yield(%)") * 100);
            //                             end;
            //                         end;
            //                         if AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Tumb. Cost Before Packing", (AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)") * 100);
            //                         AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" * Itemunitofmeasure."Qty. per Unit of Measure");
            //                         if AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Pack)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Tumb. Finish Goods Yield After Packing(%)", (AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Pack)") * 100);
            //                         if AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)" <> 0 then
            //                             AssemOrderHeader.Validate("NXT Tumb. Cost After Packing", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)");

            //                         if not checkpack then begin
            //                             AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", 0);
            //                         end;

            //                         AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
            //                         AssemOrderHeader.Modify;
            //                     end;
            //                 end;
            //         end;

            //         CurrPage.Update(true);
            //         Message('Re Cal. QTY Assembly Completed!');
            //         //Customize BW.WW LEK Wannarat 19-12-2024 
            //     end;
            // }

            action("NXT Re Cal. QTY Assembly")
            {
                ApplicationArea = all;
                Visible = not ((Rec."NXT Production Type" = Rec."NXT Production Type"::" "));
                trigger OnAction()
                var
                    AssemOrderLine: Record "Assembly Line";
                    AssemLineSumAll: Record "Assembly Line";
                    AssemLineSumItem: Record "Assembly Line";
                    AssemLineCalPorkBeef: Record "Assembly Line";
                    AssemLineCalPorkRM: Record "Assembly Line";
                    AssemLineCalRM: Record "Assembly Line";
                    AssemLineCalTumb: Record "Assembly Line";
                    AssemOrderHeader: Record "Assembly Header";
                    Litem: Record Item;
                    QtyFG: Decimal;
                    Reservation: Record "Reservation Entry";
                    ReservationTemp: Record "Reservation Entry" temporary;
                    itemtracking: Record "Item Tracking Code";
                    unitofmeasure: Record "Unit of Measure";
                    Itemunitofmeasure: Record "Item Unit of Measure";
                    BaseItemunitofmeasure: Record "Item Unit of Measure";
                    LitemBaseunit: Record Item;
                    ValueFieldConvert: Record "Unit of Measure";
                    ItemValueFieldConvert: Record "Item Unit of Measure";
                    checkpack: Boolean;
                    QuantityLot: Decimal;
                begin
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                    checkpack := false;
                    AssemOrderLine.Reset();
                    AssemOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
                    AssemOrderLine.SetFilter("Document No.", '%1', Rec."No.");
                    AssemOrderLine.SetFilter(Type, '%1', AssemOrderLine.Type::Item);
                    if AssemOrderLine.FindFirst() then begin
                        repeat
                            Litem.Reset();
                            Litem.SetFilter("No.", '%1', AssemOrderLine."No.");
                            Litem.SetFilter("Item Tracking Code", '<>%1', '');
                            if Litem.FindFirst() then begin
                                itemtracking.Reset();
                                itemtracking.SetFilter(Code, '%1', Litem."Item Tracking Code");
                                if itemtracking.FindFirst() then begin
                                    if ((itemtracking."Lot Specific Tracking") or (itemtracking."SN Specific Tracking")) then begin
                                        Reservation.Reset();
                                        Reservation.SetFilter("Source Type", '%1', 901);
                                        Reservation.SetFilter("Source Subtype", '%1', 1);
                                        Reservation.SetFilter("Source ID", '%1', AssemOrderLine."Document No.");
                                        Reservation.SetFilter("Source Ref. No.", '%1', AssemOrderLine."Line No.");
                                        if not Reservation.FindFirst() then begin
                                            Reservation.CalcSums(Quantity);
                                            if abs(AssemOrderLine.Quantity) <> abs(Reservation.Quantity) then
                                                Error('Can not Re Cal. because Item %1 Line No. %2 Item Tracking Line is incomplete!!', AssemOrderLine."No.", AssemOrderLine."Line No.");
                                        end;
                                    end;
                                end;
                            end;
                        until AssemOrderLine.Next = 0;
                    end;


                    case Rec."NXT Production Type" of
                        Rec."NXT Production Type"::Assembly:
                            begin
                                AssemLineSumAll.Reset();
                                AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
                                AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
                                if AssemLineSumAll.FindFirst() then begin
                                    repeat
                                        if Rec.Quantity <> 0 then begin
                                            AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / Rec.Quantity, 0.00001, '>'));
                                            AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
                                        end;
                                        AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
                                        if (AssemLineSumAll."NXT Material Weight(Kg)" <> 0) then begin
                                            AssemLineSumAll.Validate("NXT Cutting Yield(%)", Round((AssemLineSumAll."NXT Cutting Wt.(KG)" / AssemLineSumAll."NXT Material Weight(Kg)") * 100, 0.001));
                                        end;
                                        AssemLineSumAll.Modify;
                                    until AssemLineSumAll.Next = 0;
                                end;
                            end;
                        Rec."NXT Production Type"::"Sauce and Soup":
                            begin

                                Rec.TestField("NXT Soup Weight After Boiling(Kg)");
                                Rec.TestField("NXT Soup Total Weight Before Packing(Kg)");
                                // Rec.TestField("NXT Soup Amount Per Pack(Kg)");
                                Rec.TestField("NXT Soup Finish Goods After Packing(Pack)");

                                // Rec.Validate("NXT Total Material Weight(Kg)", 0);
                                // Rec.Validate("NXT Total Material Cost", 0);
                                // Rec.Validate("NXT Soup Average Weight par Pack", 0);
                                // Rec.Validate("NXT Soup Cost After Packing", 0);
                                // Rec.Validate("NXT Material Cost(B/kg)", 0);
                                // Rec.Validate("NXT Soup Yield After Boiling(%)", 0);
                                // Rec.Validate("NXT Soup Cost After Boiling(B/kg)", 0);
                                // Rec.Validate("NXT Soup Yield Before Packing(%)", 0);
                                // Rec.Validate("NXT Soup Cost Before Packing", 0);
                                // Rec.Validate("NXT Soup Finish Goods Yield After Packing(%)", 0);

                                AssemOrderHeader.Reset();
                                AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                if AssemOrderHeader.FindFirst() then begin
                                    if AssemOrderHeader."Unit of Measure Code" <> 'KG' then begin
                                        AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)", 'KG', AssemOrderHeader."Unit of Measure Code", AssemOrderHeader."Item No."));
                                        AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)", AssemOrderHeader."Unit of Measure Code", 'KG', AssemOrderHeader."Item No."));
                                    end else begin
                                        AssemOrderHeader.Validate("NXT Soup Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)");
                                        AssemOrderHeader.Validate("NXT Soup Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
                                    end;

                                    unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
                                    if unitofmeasure."NXT Convert Pack" then begin
                                        QtyFG := AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)";
                                    end;
                                    if unitofmeasure."NXT Convert KG" then begin
                                        QtyFG := AssemOrderHeader."NXT Soup Finish Goods After Packing(Kg)";
                                    end;

                                    if AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
                                        AssemOrderHeader."NXT Soup Amount Per Pack(Kg)" := Round(AssemOrderHeader."NXT Soup Finish Goods After Packing(Kg)" / AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)", 0.01);


                                    AssemOrderHeader.Modify;
                                end;

                                AssemLineSumAll.Reset();
                                AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
                                AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
                                if AssemLineSumAll.FindFirst() then begin
                                    repeat
                                        if QtyFG <> 0 then begin
                                            AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
                                            AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
                                        end;
                                        AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
                                        AssemLineSumAll.Modify;
                                    until AssemLineSumAll.Next = 0;
                                end;

                                AssemLineSumAll.Reset();
                                AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
                                AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
                                if AssemLineSumAll.FindFirst() then begin
                                    AssemLineSumAll.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost");

                                    AssemOrderHeader.Reset();
                                    AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                    if AssemOrderHeader.FindFirst() then begin
                                        AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineSumAll."NXT Material Weight(Kg)");
                                        AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineSumAll."NXT Material Cost");
                                        if AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Average Weight par Pack", AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
                                        if AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Cost After Packing", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)");
                                        if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
                                        if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Yield After Boiling(%)", (AssemOrderHeader."NXT Soup Weight After Boiling(Kg)" / AssemOrderHeader."NXT Total Material Weight(Kg)") * 100);
                                        if AssemOrderHeader."NXT Soup Yield After Boiling(%)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Cost After Boiling(B/kg)", (AssemOrderHeader."NXT Material Cost(B/kg)" / AssemOrderHeader."NXT Soup Yield After Boiling(%)") * 100);
                                        if AssemOrderHeader."NXT Soup Weight After Boiling(Kg)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Yield Before Packing(%)", (AssemOrderHeader."NXT Soup Total Weight Before Packing(Kg)" / AssemOrderHeader."NXT Soup Weight After Boiling(Kg)") * 100);
                                        if AssemOrderHeader."NXT Soup Yield Before Packing(%)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Cost Before Packing", (AssemOrderHeader."NXT Soup Cost After Boiling(B/kg)" / AssemOrderHeader."NXT Soup Yield Before Packing(%)") * 100);

                                        if AssemOrderHeader."NXT Soup Total Weight Before Packing(Pack)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Soup Finish Goods Yield After Packing(%)", ((AssemOrderHeader."NXT Soup Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Soup Total Weight Before Packing(Pack)") * 100));

                                        AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
                                        AssemOrderHeader.Modify;
                                    end;
                                end;
                            end;
                        // end;
                        Rec."NXT Production Type"::"Pork Cha-Shu":
                            begin
                                Itemunitofmeasure.Reset();
                                Itemunitofmeasure.SetFilter("Item No.", '%1', Rec."Item No.");
                                Itemunitofmeasure.SetFilter(Code, '%1', 'KG');
                                if Itemunitofmeasure.FindFirst() then begin
                                    Rec.TestField("NXT Pork Weight Before Packing(Kg)");
                                end;

                                // Rec.Validate("NXT Beef Total Material Weight(Kg)", 0);
                                // Rec.Validate("NXT Beef Material Cost(B/kg)", 0);
                                // Rec.Validate("NXT Beef Total Material Cost", 0);
                                // Rec.Validate("NXT Total Material Weight(Kg)", 0);
                                // Rec.Validate("NXT Total Material Cost", 0);
                                // Rec.Validate("NXT Material Cost(B/kg)", 0);
                                // Rec.Validate("NXT Pork Total Packing(B/kg)", 0);
                                // Rec.Validate("NXT Pork Material Cost Total Amt.", 0);
                                // Rec.Validate("NXT Pork Material Total Weight", 0);
                                // Rec.Validate("NXT Total After Weight Cut/Trim", 0);
                                // Rec.Validate("NXT Pork Material Cost/kg", 0);
                                // Rec.Validate("NXT Pork Cost Before Packing", 0);
                                // Rec.Validate("NXT Pork Material Cost/kg", 0);
                                // Rec.Validate("NXT Pork Yield Before Packing(%)", 0);
                                // Rec.Validate("NXT Pork Total Cost(B/kg)", 0);
                                // Rec.Validate("NXT Pork Finish Goods Yield After Packing(%)", 0);
                                // Rec.Validate("NXT Pork Cost After Packing", 0);

                                AssemOrderHeader.Reset();
                                AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                if AssemOrderHeader.FindFirst() then begin
                                    if AssemOrderHeader."Unit of Measure Code" <> 'KG' then begin
                                        AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Pork Weight Before Packing(Kg)", 'KG', AssemOrderHeader."Unit of Measure Code", AssemOrderHeader."Item No."));
                                        AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)", AssemOrderHeader."Unit of Measure Code", 'KG', AssemOrderHeader."Item No."));
                                    end else begin
                                        AssemOrderHeader.Validate("NXT Pork Weight Before Packing(Pack)", AssemOrderHeader."NXT Pork Weight Before Packing(Kg)");
                                        AssemOrderHeader.Validate("NXT Pork Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)");
                                    end;
                                end;

                                unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
                                if unitofmeasure."NXT Convert Pack" then begin
                                    // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)");
                                    QtyFG := AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)";
                                end else if unitofmeasure."NXT Convert KG" then begin
                                    // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)");
                                    QtyFG := AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)";
                                end;
                                AssemOrderHeader.Modify;

                                AssemLineSumAll.Reset();
                                AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
                                AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
                                if AssemLineSumAll.FindFirst() then begin
                                    repeat
                                        if QtyFG <> 0 then begin
                                            AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
                                            AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
                                        end;
                                        AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
                                        AssemLineSumAll.Modify;
                                    until AssemLineSumAll.Next = 0;
                                end;

                                AssemOrderHeader.Reset();
                                AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                if AssemOrderHeader.FindFirst() then begin
                                    AssemLineCalPorkBeef.Reset();
                                    AssemLineCalPorkBeef.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemLineCalPorkBeef.SetFilter("Document No.", '%1', Rec."No.");
                                    AssemLineCalPorkBeef.SetFilter(Type, '%1', AssemLineCalPorkBeef.Type::Item);
                                    AssemLineCalPorkBeef.SetFilter("NXT Pork RM Meat", '%1', true);
                                    if AssemLineCalPorkBeef.FindFirst() then begin
                                        AssemLineCalPorkBeef.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost", "NXT Pork Weight After Cut/Trim", "Unit Cost");
                                        AssemOrderHeader.Validate("NXT Beef Total Material Weight(Kg)", AssemLineCalPorkBeef."NXT Material Weight(Kg)");
                                        AssemOrderHeader.Validate("NXT Beef Material Cost(B/kg)", AssemLineCalPorkBeef."Unit Cost");
                                        AssemOrderHeader.Validate("NXT Beef Total Material Cost", AssemLineCalPorkBeef."NXT Material Cost");
                                    end;

                                    AssemLineCalPorkRM.Reset();
                                    AssemLineCalPorkRM.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemLineCalPorkRM.SetFilter("Document No.", '%1', Rec."No.");
                                    AssemLineCalPorkRM.SetFilter(Type, '%1', AssemLineCalPorkRM.Type::Item);
                                    AssemLineCalPorkRM.SetFilter("NXT Pork RM Meat", '%1', false);
                                    if AssemLineCalPorkRM.FindFirst() then begin
                                        AssemLineCalPorkRM.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost");
                                        AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineCalPorkRM."NXT Material Weight(Kg)");
                                        AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineCalPorkRM."NXT Material Cost");
                                        if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
                                    end;

                                    AssemLineCalRM.Reset();
                                    AssemLineCalRM.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemLineCalRM.SetFilter("Document No.", '%1', Rec."No.");
                                    AssemLineCalRM.SetFilter(Type, '%1', AssemLineCalRM.Type::Resource);
                                    if AssemLineCalRM.FindFirst() then begin
                                        AssemLineCalRM.CalcSums("Unit Cost");
                                        AssemOrderHeader.Validate("NXT Pork Total Packing(B/kg)", AssemLineCalRM."Unit Cost");
                                    end
                                    else
                                        AssemOrderHeader.Validate("NXT Pork Total Packing(B/kg)", 0);


                                    AssemOrderHeader.Validate("NXT Pork Material Cost Total Amt.", AssemOrderHeader."NXT Beef Total Material Cost" + AssemOrderHeader."NXT Total Material Cost");
                                    AssemOrderHeader.Validate("NXT Pork Material Total Weight", AssemOrderHeader."NXT Total Material Weight(Kg)" + AssemLineCalPorkBeef."NXT Pork Weight After Cut/Trim");
                                    AssemOrderHeader.Validate("NXT Total After Weight Cut/Trim", AssemLineCalPorkBeef."NXT Pork Weight After Cut/Trim");
                                    if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Material Cost/kg", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Material Total Weight");
                                    if AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Cost Before Packing", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Weight Before Packing(Kg)");
                                    if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Material Cost/kg", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Material Total Weight");
                                    if AssemOrderHeader."NXT Pork Material Total Weight" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Yield Before Packing(%)", (AssemOrderHeader."NXT Pork Weight Before Packing(Kg)" / AssemOrderHeader."NXT Pork Material Total Weight") * 100);
                                    AssemOrderHeader.Validate("NXT Pork Total Cost(B/kg)", AssemOrderHeader."NXT Pork Cost Before Packing" + AssemOrderHeader."NXT Pork Total Packing(B/kg)");
                                    if AssemOrderHeader."NXT Pork Weight Before Packing(Pack)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Finish Goods Yield After Packing(%)", (AssemOrderHeader."NXT Pork Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Pork Weight Before Packing(Pack)") * 100);

                                    if AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Pork Cost After Packing", AssemOrderHeader."NXT Pork Material Cost Total Amt." / AssemOrderHeader."NXT Pork Finish Goods After Packing(Kg)");
                                    AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
                                    AssemOrderHeader.Modify;
                                end;

                                // end;
                            end;
                        Rec."NXT Production Type"::Tumbling:
                            begin
                                Itemunitofmeasure.Reset();
                                Itemunitofmeasure.SetFilter("Item No.", '%1', Rec."Item No.");
                                Itemunitofmeasure.SetFilter(Code, '%1', 'PK');
                                if Itemunitofmeasure.FindFirst() then begin
                                    Rec.TestField("NXT Tumb. Finish Goods After Packing(Pack)");
                                    checkpack := true;
                                end;

                                // AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", 0);
                                // AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", 0);
                                // Rec.Validate("NXT Total Material Weight(Kg)", 0);
                                // Rec.Validate("NXT Total Material Cost", 0);
                                // Rec.Validate("NXT Material Cost(B/kg)", 0);
                                // Rec.Validate("NXT Tumb. Cost Finished(B/kg)", 0);
                                // Rec.Validate("NXT Tumb. Cost After Yield per Pack", 0);
                                // Rec.Validate("NXT Tumb. Packing Yield(%)", 0);
                                // Rec.Validate("NXT Tumb. Cost Before Packing", 0);
                                // Rec.Validate("NXT Tumb. Finish Goods Yield After Packing(%)", 0);
                                // Rec.Validate("NXT Tumb. Cost After Packing", 0);


                                AssemOrderHeader.Reset();
                                AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                if AssemOrderHeader.FindFirst() then begin
                                    if AssemOrderHeader."Unit of Measure Code" <> 'KG' then begin
                                        AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)", 'KG', AssemOrderHeader."Unit of Measure Code", AssemOrderHeader."Item No."));
                                        AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader.ConvertUoMWithValidation(AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)", AssemOrderHeader."Unit of Measure Code", 'KG', AssemOrderHeader."Item No."));
                                    end else begin
                                        AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)");
                                        AssemOrderHeader.Validate("NXT Tumb. Finish Goods After Packing(Kg)", AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)");
                                    end;

                                    unitofmeasure.Get(AssemOrderHeader."Unit of Measure Code");
                                    if unitofmeasure."NXT Convert Pack" then begin
                                        // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)");
                                        QtyFG := AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)";
                                    end else if unitofmeasure."NXT Convert KG" then begin
                                        // AssemOrderHeader.Validate(Quantity, AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)");
                                        QtyFG := AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)";
                                    end;
                                    AssemOrderHeader.Modify;
                                end;

                                AssemLineSumAll.Reset();
                                AssemLineSumAll.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemLineSumAll.SetFilter("Document No.", '%1', Rec."No.");
                                AssemLineSumAll.SetFilter(Type, '%1', AssemLineSumAll.Type::Item);
                                if AssemLineSumAll.FindFirst() then begin
                                    repeat
                                        if QtyFG <> 0 then begin
                                            AssemLineSumAll.Validate("Quantity per", Round(AssemLineSumAll."NXT Material Weight(Kg)" / QtyFG, 0.00001, '>'));
                                            AssemLineSumAll.Validate("Quantity to Consume", AssemLineSumAll."NXT Material Weight(Kg)");
                                        end;
                                        AssemLineSumAll.Validate("NXT Material Cost", AssemLineSumAll."NXT Material Weight(Kg)" * AssemLineSumAll."Unit Cost");
                                        AssemLineSumAll.Modify;
                                    until AssemLineSumAll.Next = 0;
                                end;

                                AssemOrderHeader.Reset();
                                AssemOrderHeader.SetFilter("Document Type", '%1', Rec."Document Type");
                                AssemOrderHeader.SetFilter("No.", '%1', Rec."No.");
                                if AssemOrderHeader.FindFirst() then begin
                                    AssemLineCalPorkRM.Reset();
                                    AssemLineCalPorkRM.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemLineCalPorkRM.SetFilter("Document No.", '%1', Rec."No.");
                                    AssemLineCalPorkRM.SetFilter(Type, '%1', AssemLineCalPorkRM.Type::Item);
                                    if AssemLineCalPorkRM.FindFirst() then begin
                                        AssemLineCalPorkRM.CalcSums("NXT Material Weight(Kg)", "NXT Material Cost", "NXT Tumb. Cutting Wt.");

                                        AssemOrderHeader.Validate("NXT Total Material Weight(Kg)", AssemLineCalPorkRM."NXT Material Weight(Kg)");
                                        AssemOrderHeader.Validate("NXT Total Material Cost", AssemLineCalPorkRM."NXT Material Cost");
                                        if AssemOrderHeader."NXT Total Material Weight(Kg)" <> 0 then
                                            AssemOrderHeader.Validate("NXT Material Cost(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Total Material Weight(Kg)");
                                        if AssemLineCalPorkRM."NXT Tumb. Cutting Wt." <> 0 then
                                            AssemOrderHeader.Validate("NXT Tumb. Cost Finished(B/kg)", AssemOrderHeader."NXT Total Material Cost" / AssemLineCalPorkRM."NXT Tumb. Cutting Wt.");
                                    end;

                                    AssemLineCalRM.Reset();
                                    AssemLineCalRM.SetFilter("Document Type", '%1', Rec."Document Type");
                                    AssemLineCalRM.SetFilter("Document No.", '%1', Rec."No.");
                                    AssemLineCalRM.SetFilter(Type, '%1', AssemLineCalRM.Type::Resource);
                                    if AssemLineCalRM.FindFirst() then begin
                                        AssemLineCalRM.CalcSums("Unit Cost");
                                        AssemOrderHeader.Validate("NXT Tumb. Total Packing(B/kg)", AssemLineCalRM."Unit Cost");
                                        AssemOrderHeader.Validate("NXT Tumb. Total Cost(B/kg)", AssemOrderHeader."NXT Tumb. Cost Finished(B/kg)" + AssemOrderHeader."NXT Tumb. Total Packing(B/kg)");
                                        AssemOrderHeader.Validate("NXT Tumb. Cost per Pack", AssemOrderHeader."NXT Tumb. Total Cost(B/kg)" / 2);
                                        Litem.Reset();
                                        if Litem.Get(AssemOrderHeader."Item No.") then begin
                                            Litem.TestField("NXT Yield % Item Card");
                                            AssemOrderHeader.Validate("NXT Tumb. Packing Yield(%)", Litem."NXT Yield % Item Card");
                                            if AssemOrderHeader."NXT Tumb. Packing Yield(%)" <> 0 then
                                                AssemOrderHeader.Validate("NXT Tumb. Cost After Yield per Pack", (AssemOrderHeader."NXT Tumb. Cost per Pack" / AssemOrderHeader."NXT Tumb. Packing Yield(%)") * 100);
                                        end;
                                    end;
                                    if AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Tumb. Cost Before Packing", Round(AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Kg)", 0.01));
                                    if AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Pack)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Tumb. Finish Goods Yield After Packing(%)", (AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Pack)" / AssemOrderHeader."NXT Tumb. Total Weight Before Packing(Pack)") * 100);
                                    if AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)" <> 0 then
                                        AssemOrderHeader.Validate("NXT Tumb. Cost After Packing", AssemOrderHeader."NXT Total Material Cost" / AssemOrderHeader."NXT Tumb. Finish Goods After Packing(Kg)");

                                    if not checkpack then begin
                                        AssemOrderHeader.Validate("NXT Tumb. Total Weight Before Packing(Pack)", 0);
                                    end;

                                    AssemOrderHeader."NXT Re Cal. QTY Assemblys" := true;
                                    AssemOrderHeader.Modify;
                                end;
                            end;
                    end;

                    CurrPage.Update(true);
                    Message('Re Cal. QTY Assembly Completed!');
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                end;
            }
            action("NXT Tumbling Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                trigger OnAction()
                var
                    AssemOrder: Record "Assembly Header";
                begin
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Tumbling Order Report", true, true, AssemOrder);
                    end;
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                end;
            }
            action("NXT Pork Cha-Shu Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                trigger OnAction()
                var
                    AssemOrder: Record "Assembly Header";
                begin
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Pork Cha-Shu Report", true, true, AssemOrder);
                    end;
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                end;
            }
            action("NXT Sauce and Soup Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                trigger OnAction()
                var
                    AssemOrder: Record "Assembly Header";
                begin
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Saurce and Soup Report", true, true, AssemOrder);
                    end;
                    //Customize BW.WW LEK Wannarat 19-12-2024 
                end;
            }

        }


        addafter(Category_Category6)
        {
            actionref("NXT Re Cal. QTY Assemblys"; "NXT Re Cal. QTY Assembly")
            {
            }
            actionref("NXT Tumbling Orders"; "NXT Tumbling Report")
            {
            }
            actionref("NXT Sauce and Soup Orders"; "NXT Sauce and Soup Report")
            {
            }
            actionref("NXT Pork Cha-Shu Orders"; "NXT Pork Cha-Shu Report")
            {
            }
        }
        //Customize BW.PT 13-02-2025 ASB2502-0173
        modify(AssemblyOrder)
        {
            Visible = false;
        }
        addafter(Print)
        {
            action("NXT AssemblyOrder")
            {
                Caption = 'NXT Assembly Order';
                Image = Print;
                ApplicationArea = All;

                trigger OnAction()
                var
                    AssemblyHeader: Record "Assembly Header";
                begin
                    AssemblyHeader.Reset();
                    AssemblyHeader.SetRange("Document Type", Rec."Document Type");
                    AssemblyHeader.SetRange("No.", Rec."No.");
                    // if AssemblyHeader.FindFirst() then
                    REPORT.RUN(Report::"NXT Assembly Order", TRUE, TRUE, AssemblyHeader);
                end;
            }
        }
        addlast(Category_Report)
        {
            actionref("NXT AssemblyOrders"; "NXT AssemblyOrder")
            {
            }
        }
        //Customize BW.PT 13-02-2025 ASB2502-0173
    }

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then
            StytesPork := 'Unfavorable';
        if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
            StytesTumbling := 'Unfavorable';
        if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then
            StytesSoup := 'Unfavorable';
    end;

    trigger OnOpenPage()
    var
        Selected: Integer;
    begin
        if Rec."No." <> '' then begin
            if Rec."NXT Production Type" = Rec."NXT Production Type"::" " then begin
                Selected := Dialog.StrMenu('Assembly,Pork Cha-Shu,Sauce and Soup,Tumbling', 1, 'Please Specify Production Type');

                case Selected of
                    1:
                        begin
                            Rec."NXT Production Type" := Rec."NXT Production Type"::Assembly;
                        end;
                    2:
                        begin
                            Rec."NXT Production Type" := Rec."NXT Production Type"::"Pork Cha-Shu";
                        end;
                    3:
                        begin
                            Rec."NXT Production Type" := Rec."NXT Production Type"::"Sauce and Soup";
                        end;
                    4:
                        begin
                            Rec."NXT Production Type" := Rec."NXT Production Type"::Tumbling;
                        end;
                    else begin
                        Rec."NXT Production Type" := Rec."NXT Production Type"::Assembly;
                    end;
                end;
            end;
            // if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
            //     if Rec."NXT Pork Material Total Weight" <> 0 then
            //         Rec.Validate("NXT Pork Material Cost/kg", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Material Total Weight");
            //     if Rec."NXT Pork Material Total Weight" <> 0 then
            //         Rec.Validate("NXT Pork Yield Before Packing(%)", Rec."NXT Pork Weight Before Packing(Kg)" / Rec."NXT Pork Material Total Weight");
            //     if Rec."NXT Pork Weight Before Packing(Kg)" <> 0 then
            //         Rec.Validate("NXT Pork Cost Before Packing", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Weight Before Packing(Kg)");
            // end;
            Rec.Modify;
        end;
    end;

    trigger OnModifyRecord(): Boolean
    var
        AssOrderLine: Record "Assembly Line";
    begin
        if Rec."NXT Re Cal. QTY Assemblys" then
            Rec."NXT Re Cal. QTY Assemblys" := false;

        AssOrderLine.Reset();
        AssOrderLine.SetFilter("Document Type", '%1', Rec."Document Type");
        AssOrderLine.SetFilter("Document No.", '%1', Rec."No.");
        if AssOrderLine.FindFirst() then begin
            AssOrderLine.ModifyAll("NXT Production Type", Rec."NXT Production Type", true);
        end;
    end;

    var
        StytesPork: text[100];
        StytesTumbling: text[100];
        StytesSoup: text[100];
}