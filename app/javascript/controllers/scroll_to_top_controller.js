import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]

  connect() {
    this.checkScroll()
    document.addEventListener('scroll', this.checkScroll.bind(this))
  }

  disconnect() {
    document.removeEventListener('scroll', this.checkScroll.bind(this))
  }

  checkScroll() {
    if (window.scrollY > 300) {
      this.buttonTarget.classList.add('visible')
    } else {
      this.buttonTarget.classList.remove('visible')
    }
  }

  scrollToTop() {
    window.scrollTo({
      top: 0,
      behavior: 'smooth'
    })
  }
}
