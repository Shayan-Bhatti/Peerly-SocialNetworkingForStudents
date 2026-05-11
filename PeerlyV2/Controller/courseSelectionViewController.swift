//
//  courseSelectionViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-27.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift
import CoreLocation
import MapKit
class courseSelectionViewController: UIViewController, CLLocationManagerDelegate {

    
    
    var buttons: [UIButton:Bool] = [:]
    var userCourses = [String]()
    var userPostIDs = [String]()
    
    
    let locationManager = CLLocationManager()
    
    @IBOutlet weak var toggleButtonWorldStudies: UIButton!
    @IBOutlet weak var toggleButtonEnglish: UIButton!
    @IBOutlet weak var toggleButtonMath: UIButton!
    @IBOutlet weak var toggleButtonFrench: UIButton!
    @IBOutlet weak var toggleButtonBusiness: UIButton!
    @IBOutlet weak var toggleButtonArts: UIButton!
    @IBOutlet weak var toggleButtonBiology: UIButton!
    @IBOutlet weak var toggleButtonComputerSci: UIButton!
    @IBOutlet weak var toggleButtonPhysics: UIButton!
    @IBOutlet weak var toggleButtonChem: UIButton!
    @IBOutlet weak var toggleButtonSocialSciences: UIButton!
    override func viewDidLoad() {
        
        
        super.viewDidLoad()
        buttons[toggleButtonWorldStudies] = false
        buttons[toggleButtonEnglish] = false
        buttons[toggleButtonMath] = false
        buttons[toggleButtonFrench] = false
        buttons[toggleButtonBusiness] = false
        buttons[toggleButtonArts] = false
        buttons[toggleButtonBiology] = false
        buttons[toggleButtonComputerSci] = false
        buttons[toggleButtonPhysics] = false
        buttons[toggleButtonChem] = false
        buttons[toggleButtonSocialSciences] = false
        
        buttonChangeColor()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)

        
    }
    
    
    
    @IBAction func ButtonClicked(_ sender: UIButton) {
        guard let currentState = buttons[sender] else{return}
        buttons[sender] = !currentState
        buttonChangeColor()
    }
    func buttonChangeColor(){
        for (button, state) in buttons{
            if state{
                button.tintColor = UIColor.buttonOnColour
            }else{
                button.tintColor = UIColor.peerlySignitureColour
            }
        }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
            if let location = locations.last {
                let latitude = location.coordinate.latitude
                let longitude = location.coordinate.longitude
                let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
                Database.database().reference().child("users").child(userUid!).child("Location").setValue(["Latitude": latitude,"Longitude" : longitude]  as [String : Any])
            }
        
        }
   
    @IBAction func continueButtonClicked(_ sender: Any) {
        var notSelectedCourse = 0
        for (button, state) in buttons{
            if state{
                switch button{
                case toggleButtonWorldStudies:
                    userCourses.append("Canadian or World Studies")
                case toggleButtonEnglish:
                    userCourses.append("English")
                case toggleButtonFrench:
                    userCourses.append("French")
                case toggleButtonBusiness:
                    userCourses.append("Business")
                case toggleButtonArts:
                    userCourses.append("Arts")
                case toggleButtonBiology:
                    userCourses.append("Biology")
                case toggleButtonComputerSci:
                    userCourses.append("Computer Science")
                case toggleButtonPhysics:
                    userCourses.append("Physics")
                case toggleButtonChem:
                    userCourses.append("Chemistry")
                case toggleButtonSocialSciences:
                    userCourses.append("Social Sciences")
                default:
                    userCourses.append("Math")
                }
            }else{
                notSelectedCourse += 1
            }
        }
        
        if notSelectedCourse == 11{
            print("error")
            return
        }
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        print(userCourses)
        Database.database().reference().child("users").child(userUid!).child("courses").setValue(["courses": userCourses]  as [String : Any])
        
        
       
        self.performSegue(withIdentifier: "peerlyAppFeedFromNewUser", sender: nil)
        locationManager.stopUpdatingLocation()
    }
        
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
