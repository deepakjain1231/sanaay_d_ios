//
//  SelectTestModeVC.swift
//  SaNaaY_D
//
//  Created by DEEPAK JAIN on 08/10/24.
//

import UIKit

class SelectTestModeVC: UIViewController, delegate_Pulse_DoneAction {
    
    var is_selelction = ScreenType.rapid_mode
    @IBOutlet weak var lbl_navHeader: UILabel!
    @IBOutlet weak var lbl_title: UILabel!
    @IBOutlet weak var lbl_rapid_mode: UILabel!
    @IBOutlet weak var lbl_rapid_mode2_5_min: UILabel!
    @IBOutlet weak var lbl_complete_mode: UILabel!
    @IBOutlet weak var btn_rapid_mode: UIControl!
    @IBOutlet weak var btn_complete_mode: UIControl!
    @IBOutlet weak var btn_continue: UIControl!
    @IBOutlet weak var img_rapid_mode: UIImageView!
    @IBOutlet weak var img_complete_mode: UIImageView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
    func AlertClose() {
        let alert = UIAlertController.init(title: nil, message: "", preferredStyle: UIAlertController.Style.alert)
        
        let attributedMessage = NSMutableAttributedString(string: "Are you sure you want to close this test?", attributes: [NSAttributedString.Key.font: UIFont.AppFontMedium(16)])
        alert.setValue(attributedMessage, forKey: "attributedMessage")
        
        let actionCancel = UIAlertAction.init(title: "Cancel", style: UIAlertAction.Style.cancel, handler: { (action) in
            alert.dismiss(animated: true, completion: nil)
        })
        
        let actionOK = UIAlertAction.init(title: "Yes", style: UIAlertAction.Style.default, handler: { (action) in

            var is_back = false
            if let stackVCs = self.navigationController?.viewControllers {
                if let activeSubVC = stackVCs.first(where: { type(of: $0) == HomeVC.self }) {
                    is_back = true
                    self.navigationController?.popToViewController(activeSubVC, animated: true)
                }
            }
            
            if is_back == false {
                self.navigationController?.popViewController(animated: true)
            }
        })
        
        alert.addAction(actionOK)
        alert.addAction(actionCancel)
        self.present(alert, animated: true, completion: nil)
        for textfield: UIView in (alert.textFields ?? [])! {
            let container: UIView = textfield.superview!
            let effectView: UIView = container.superview!.subviews[0]
            container.backgroundColor = UIColor.clear
            effectView.removeFromSuperview()
        }
    }
    
    //MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        self.AlertClose()
    }
    
    @IBAction func btn_Rapid_mode_Action(_ sender: UIControl) {
        UIView.animate(withDuration: 0.3) {
            self.is_selelction = ScreenType.rapid_mode
            self.img_rapid_mode.image = UIImage.init(named: "icon_selected")
            self.img_complete_mode.image = UIImage.init(named: "icon_unselected")
        }
    }
    
    @IBAction func btn_Complete_assessment_Action(_ sender: UIControl) {
        UIView.animate(withDuration: 0.3) {
            self.is_selelction = ScreenType.complete_assessment
            self.img_complete_mode.image = UIImage.init(named: "icon_selected")
            self.img_rapid_mode.image = UIImage.init(named: "icon_unselected")
        }
    }
    
    @IBAction func btn_Continue_Action(_ sender: UIControl) {
        if self.is_selelction == ScreenType.rapid_mode {
            appDelegate.dic_patient_response?.assessment_mode = "rapid_assessment"
            self.gotoPulseAssessmentInstruction()
        }
        else {
            appDelegate.dic_patient_response?.assessment_mode = "complete_assessment"
            let vc = SelectVikritiTest.instantiate(fromAppStoryboard: .Assessment)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func gotoPulseAssessmentInstruction() {
        ARBleManager.shareInstance.isBluetoothPermissionGiven(fromVC: self)
        if ARBleManager.shareInstance.isBleEnable {
            if let parent = appDelegate.window?.rootViewController {
                let objDialouge = PulseInstructionVC(nibName:"PulseInstructionVC", bundle:nil)
                objDialouge.delegate = self
                parent.addChild(objDialouge)
                objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
                parent.view.addSubview((objDialouge.view)!)
                objDialouge.didMove(toParent: parent)
            }
        }
    }
    
    func doneClicked_Action(_ isClicked: Bool) {
        let vc = ARBPLOximeterReaderVC.instantiate(fromAppStoryboard: .BPLDevices)
        vc.dic_response = appDelegate.dic_patient_response
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

