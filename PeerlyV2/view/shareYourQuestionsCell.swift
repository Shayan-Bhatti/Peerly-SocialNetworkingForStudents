//
//  shareYourQuestionsCell.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-17.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import Swift

class shareYourQuestionsCell: UITableViewCell {
    
    @IBOutlet weak var userImgView: UIImageView!
    @IBOutlet weak var shareBtn: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func makePostCell(userImgURL: String){
        let httpsReference = Storage.storage().reference(forURL: userImgURL)
        
        httpsReference.getData(maxSize: 1 * 1024 * 1024) { data, error in
          if let error = error {
            // Uh-oh, an error occurred!
          } else {
            // Data for "images/island.jpg" is returned
            let image = UIImage(data: data!)
            self.userImgView.image = image
          }
        }
        

    }

}
